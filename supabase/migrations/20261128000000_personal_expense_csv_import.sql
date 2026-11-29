-- Personal Expense CSV Import
-- Applied to project bizos via Supabase MCP.
--
-- Additive only:
--   1. personal_expenses.expense_time  (nullable; preserves the CSV time of day)
--   2. Unique per-owner category name index (case/space-insensitive) so category
--      creation is concurrency-safe and duplicates are impossible.
--   3. import_personal_expenses_csv(p_rows, p_dry_run) RPC (SECURITY INVOKER).
--      Owner is always derived from auth.uid() via public.current_app_user_id();
--      no owner id is accepted from the client.
--
-- Duplicate protection reuses the existing unique index
--   personal_expenses_owner_idempotency_key_unique (owner_id, idempotency_key)
-- with keys of the form  csv:v1:<sha256 of canonical row>:<occurrence>.

-- 1. Time of day -----------------------------------------------------------
alter table public.personal_expenses
  add column if not exists expense_time time without time zone;

comment on column public.personal_expenses.expense_time is
  'Optional time of day of the expense (set by CSV import when the source has a time).';

-- 2. Category uniqueness ---------------------------------------------------
create unique index if not exists personal_expense_categories_owner_name_unique
  on public.personal_expense_categories
     (owner_id, lower(regexp_replace(btrim(name), '\s+', ' ', 'g')))
  where owner_id is not null;

-- 3. Import RPC ------------------------------------------------------------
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
  -- Authentication / authorisation --------------------------------------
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

  -- Payload shape ---------------------------------------------------------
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

  -- Server-side validation (never trust the client) ------------------------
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

  -- Normalise rows ----------------------------------------------------------
  create temp table if not exists pg_temp._pe_import (
    row_no        int primary key,
    expense_date  date not null,
    expense_time  time,
    cat_clean     text not null,
    cat_key       text not null,
    amount        numeric not null,
    description   text not null,
    row_hash      text,
    occurrence    int,
    idem_key      text,
    resolved_cat  text,
    is_new_cat    boolean default false,
    is_duplicate  boolean default false
  ) on commit drop;
  truncate pg_temp._pe_import;

  insert into pg_temp._pe_import (row_no, expense_date, expense_time, cat_clean, cat_key, amount, description)
  select r.row_no,
         r.expense_date::date,
         nullif(r.expense_time, '')::time,
         regexp_replace(btrim(r.category), '\s+', ' ', 'g'),
         lower(regexp_replace(btrim(r.category), '\s+', ' ', 'g')),
         r.amount::numeric,
         btrim(coalesce(r.description, ''))
    from jsonb_to_recordset(p_rows) as r(
      row_no int, expense_date text, expense_time text, category text,
      amount text, currency text, description text);

  -- Stable idempotency key per row (identical rows get occurrence 1, 2, ...)
  update pg_temp._pe_import i
     set row_hash = encode(sha256(convert_to(concat_ws('|',
           to_char(i.expense_date, 'YYYY-MM-DD'),
           coalesce(to_char(i.expense_time, 'HH24:MI:SS'), ''),
           i.cat_key,
           trim_scale(i.amount)::text,
           v_currency,
           i.description), 'UTF8')), 'hex');

  update pg_temp._pe_import i
     set occurrence = o.occ,
         idem_key   = 'csv:v1:' || i.row_hash || ':' || o.occ
    from (select row_no, row_number() over (partition by row_hash order by row_no) as occ
            from pg_temp._pe_import) o
   where o.row_no = i.row_no;

  update pg_temp._pe_import i
     set is_duplicate = true
   where exists (select 1 from public.personal_expenses e
                  where e.owner_id = v_owner and e.idempotency_key = i.idem_key);

  -- Category resolution: user's own categories first, then system ones --------
  update pg_temp._pe_import i
     set resolved_cat = coalesce(
           (select c.name from public.personal_expense_categories c
             where c.owner_id = v_owner
               and lower(regexp_replace(btrim(c.name), '\s+', ' ', 'g')) = i.cat_key
             limit 1),
           (select s from unnest(v_system_categories) s where lower(s) = i.cat_key limit 1));

  update pg_temp._pe_import set is_new_cat = (resolved_cat is null);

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

comment on function public.import_personal_expenses_csv(jsonb, boolean) is
  'Imports personal expenses for the caller (owner from auth.uid()). p_dry_run=true returns a preview without writing.';
