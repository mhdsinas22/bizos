-- Fix: import_personal_expenses_csv failed through the API with
--   ERROR 21000: UPDATE requires a WHERE clause
-- because Supabase's API role (authenticator) preloads the `safeupdate`
-- extension, which rejects UPDATE/DELETE statements without a WHERE clause.
--
-- The staging table is now filled with every derived value (hash, occurrence,
-- idempotency key, resolved category, duplicate flag) in a single
-- INSERT ... SELECT. The only remaining UPDATE has a WHERE clause.
-- Behaviour, inputs and output shape are unchanged.

create or replace function public.import_personal_expenses_csv(
  p_rows jsonb,
  p_dry_run boolean default true
)
returns jsonb
language plpgsql
security invoker
set search_path = ''
as $$
declare
  -- Must mirror the system categories the app shows
  -- (PersonalExpenseRemoteDatasourceImpl.getCategories systemOrder).
  v_system_categories constant text[] := array[
    'Food','Travel','Fuel','Shopping','Medical','Family',
    'Education','Entertainment','Bills','Investment','Other'
  ];
  v_default_icon  constant text := 'local_offer';
  v_default_color constant text := '#4CAF50';
  v_max_rows      constant int  := 5000;

  v_owner     uuid;
  v_role      text;
  v_currency  text;
  v_count     int;
  v_rec       record;
  v_result    jsonb;
  v_created   text[] := '{}';
  v_inserted  int := 0;
begin
  -- Authentication / authorisation ------------------------------------------
  if auth.uid() is null then
    raise exception 'NOT_AUTHENTICATED: You must be signed in to import expenses.'
      using errcode = '28000';
  end if;

  v_owner := public.current_app_user_id();
  if v_owner is null then
    raise exception 'PROFILE_NOT_FOUND: No user profile is linked to this account.'
      using errcode = '28000';
  end if;

  select u.role, upper(btrim(u.currency_code))
    into v_role, v_currency
    from public.users u
   where u.id = v_owner;

  if lower(coalesce(v_role, '')) <> 'owner' then
    raise exception 'FORBIDDEN: Personal Expense import is restricted to owners.'
      using errcode = '42501';
  end if;

  -- Payload shape -------------------------------------------------------------
  if p_rows is null or jsonb_typeof(p_rows) <> 'array' then
    raise exception 'INVALID_PAYLOAD: Rows must be a JSON array.'
      using errcode = '22023';
  end if;

  v_count := jsonb_array_length(p_rows);
  if v_count = 0 then
    raise exception 'EMPTY_IMPORT: There are no valid rows to import.'
      using errcode = '22023';
  end if;
  if v_count > v_max_rows then
    raise exception 'TOO_MANY_ROWS: A single import is limited to % rows.', v_max_rows
      using errcode = '22023';
  end if;

  -- Server-side validation (never trust the client) ---------------------------
  for v_rec in
    select *
      from jsonb_to_recordset(p_rows) as r(
        row_no int, expense_date text, expense_time text, category text,
        amount text, currency text, description text)
  loop
    if v_rec.row_no is null then
      raise exception 'INVALID_ROW: Every row needs a row number.' using errcode = '22023';
    end if;
    if v_rec.expense_date is null or v_rec.expense_date !~ '^\d{4}-\d{2}-\d{2}$' then
      raise exception 'INVALID_ROW: Row %: invalid date "%".', v_rec.row_no, v_rec.expense_date
        using errcode = '22023';
    end if;
    begin
      perform v_rec.expense_date::date;
    exception when others then
      raise exception 'INVALID_ROW: Row %: invalid date "%".', v_rec.row_no, v_rec.expense_date
        using errcode = '22023';
    end;
    if v_rec.expense_time is not null and v_rec.expense_time <> ''
       and v_rec.expense_time !~ '^([01]\d|2[0-3]):[0-5]\d(:[0-5]\d)?$' then
      raise exception 'INVALID_ROW: Row %: invalid time "%".', v_rec.row_no, v_rec.expense_time
        using errcode = '22023';
    end if;
    if v_rec.amount is null or v_rec.amount !~ '^\d{1,12}(\.\d{1,6})?$'
       or v_rec.amount::numeric <= 0 then
      raise exception 'INVALID_ROW: Row %: invalid amount "%".', v_rec.row_no, v_rec.amount
        using errcode = '22023';
    end if;
    if upper(btrim(coalesce(v_rec.currency, ''))) <> v_currency then
      raise exception 'CURRENCY_MISMATCH: Row %: currency "%" does not match your account currency %.',
        v_rec.row_no, v_rec.currency, v_currency
        using errcode = '22023';
    end if;
    if btrim(coalesce(v_rec.category, '')) = '' or length(btrim(v_rec.category)) > 100 then
      raise exception 'INVALID_ROW: Row %: category is missing or too long.', v_rec.row_no
        using errcode = '22023';
    end if;
    if length(coalesce(v_rec.description, '')) > 2000 then
      raise exception 'INVALID_ROW: Row %: description is too long.', v_rec.row_no
        using errcode = '22023';
    end if;
  end loop;

  if (select count(distinct (e->>'row_no')) from jsonb_array_elements(p_rows) e) <> v_count then
    raise exception 'INVALID_PAYLOAD: Row numbers must be unique.' using errcode = '22023';
  end if;

  -- Stage every row with all derived values in ONE statement -----------------
  create temp table if not exists pg_temp._pe_import (
    row_no        int primary key,
    expense_date  date not null,
    expense_time  time,
    cat_clean     text not null,
    cat_key       text not null,
    amount        numeric not null,
    description   text not null,
    occurrence    int not null,
    idem_key      text not null,
    resolved_cat  text,
    is_new_cat    boolean not null,
    is_duplicate  boolean not null
  ) on commit drop;
  truncate pg_temp._pe_import;

  insert into pg_temp._pe_import (
    row_no, expense_date, expense_time, cat_clean, cat_key, amount, description,
    occurrence, idem_key, resolved_cat, is_new_cat, is_duplicate)
  with src as (
    select r.row_no,
           r.expense_date::date                                      as expense_date,
           nullif(r.expense_time, '')::time                          as expense_time,
           regexp_replace(btrim(r.category), '\s+', ' ', 'g')        as cat_clean,
           lower(regexp_replace(btrim(r.category), '\s+', ' ', 'g')) as cat_key,
           r.amount::numeric                                         as amount,
           btrim(coalesce(r.description, ''))                        as description
      from jsonb_to_recordset(p_rows) as r(
        row_no int, expense_date text, expense_time text, category text,
        amount text, currency text, description text)
  ), hashed as (
    -- Stable content hash; identical rows get occurrence 1, 2, ...
    select s.*,
           encode(sha256(convert_to(concat_ws('|',
             to_char(s.expense_date, 'YYYY-MM-DD'),
             coalesce(to_char(s.expense_time, 'HH24:MI:SS'), ''),
             s.cat_key,
             trim_scale(s.amount)::text,
             v_currency,
             s.description), 'UTF8')), 'hex') as row_hash
      from src s
  ), keyed as (
    select h.*,
           row_number() over (partition by h.row_hash order by h.row_no) as occurrence
      from hashed h
  ), resolved as (
    -- Category: the user's own categories first, then system ones
    select k.*,
           'csv:v1:' || k.row_hash || ':' || k.occurrence as idem_key,
           coalesce(
             (select c.name from public.personal_expense_categories c
               where c.owner_id = v_owner
                 and lower(regexp_replace(btrim(c.name), '\s+', ' ', 'g')) = k.cat_key
               limit 1),
             (select s from unnest(v_system_categories) s where lower(s) = k.cat_key limit 1)
           ) as resolved_cat
      from keyed k
  )
  select x.row_no, x.expense_date, x.expense_time, x.cat_clean, x.cat_key, x.amount,
         x.description, x.occurrence, x.idem_key, x.resolved_cat,
         x.resolved_cat is null,
         exists (select 1 from public.personal_expenses e
                  where e.owner_id = v_owner and e.idempotency_key = x.idem_key)
    from resolved x;

  if not p_dry_run then
    -- Create missing categories (concurrency-safe; never renames existing ones)
    with wanted as (
      select distinct on (cat_key) cat_key, cat_clean
        from pg_temp._pe_import
       where resolved_cat is null and not is_duplicate
       order by cat_key, row_no
    ), ins as (
      insert into public.personal_expense_categories (owner_id, name, icon, color, is_system)
      select v_owner, w.cat_clean, v_default_icon, v_default_color, false
        from wanted w
      on conflict (owner_id, (lower(regexp_replace(btrim(name), '\s+', ' ', 'g'))))
        where owner_id is not null
      do nothing
      returning name
    )
    select coalesce(array_agg(name order by name), '{}') into v_created from ins;

    -- Re-resolve (picks up categories created here or by a concurrent import)
    update pg_temp._pe_import i
       set resolved_cat = c.name
      from public.personal_expense_categories c
     where i.resolved_cat is null
       and c.owner_id = v_owner
       and lower(regexp_replace(btrim(c.name), '\s+', ' ', 'g')) = i.cat_key;

    if exists (select 1 from pg_temp._pe_import where resolved_cat is null and not is_duplicate) then
      raise exception 'CATEGORY_RESOLUTION_FAILED: Could not resolve a category.' using errcode = 'P0001';
    end if;

    with ins as (
      insert into public.personal_expenses
        (owner_id, amount, category, description, expense_date, expense_time, idempotency_key)
      select v_owner, i.amount, i.resolved_cat, i.description, i.expense_date, i.expense_time, i.idem_key
        from pg_temp._pe_import i
       where not i.is_duplicate
       order by i.row_no
      on conflict (owner_id, idempotency_key) where idempotency_key is not null
      do nothing
      returning 1
    )
    select count(*) into v_inserted from ins;
  end if;

  select jsonb_build_object(
    'dry_run', p_dry_run,
    'currency', v_currency,
    'total_rows', v_count,
    'imported', v_inserted,
    'skipped_duplicates', case when p_dry_run
                               then (select count(*) from pg_temp._pe_import where is_duplicate)
                               else v_count - v_inserted end,
    'created_categories', to_jsonb(v_created),
    'existing_categories', coalesce((select jsonb_agg(distinct resolved_cat)
                                       from pg_temp._pe_import
                                      where not is_new_cat and not is_duplicate), '[]'::jsonb),
    'new_categories', coalesce((select jsonb_agg(x.cat_clean order by x.cat_clean) from (
                                  select distinct on (cat_key) cat_key, cat_clean
                                    from pg_temp._pe_import
                                   where is_new_cat and not is_duplicate
                                   order by cat_key, row_no) x), '[]'::jsonb),
    'total_amount', coalesce((select sum(amount) from pg_temp._pe_import where not is_duplicate), 0),
    'rows', coalesce((select jsonb_agg(jsonb_build_object(
                         'row_no', i.row_no,
                         'duplicate', i.is_duplicate,
                         'occurrence', i.occurrence,
                         'category', coalesce(i.resolved_cat, i.cat_clean),
                         'new_category', i.is_new_cat)
                       order by i.row_no)
                       from pg_temp._pe_import i), '[]'::jsonb)
  ) into v_result;

  return v_result;
end;
$$;

revoke all on function public.import_personal_expenses_csv(jsonb, boolean) from public, anon;
grant execute on function public.import_personal_expenses_csv(jsonb, boolean) to authenticated;
