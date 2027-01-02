-- Personal Habits, Completions, Levels & Security System
-- Enforces:
-- 1. Strict multi-tenant isolation per owner (owner_id = public.current_app_user_id())
-- 2. Habits are permanently non-deletable once created (Privilege + RLS + Trigger)
-- 3. Atomic completion toggle RPC (SECURITY INVOKER)

-- 1. personal_habits table ---------------------------------------------------
create table if not exists public.personal_habits (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default public.current_app_user_id()
    references public.users(id) on delete cascade,
  name text not null,
  icon_key text not null default 'book',
  color_hex text not null default '#4CAF50',
  frequency_type text not null default 'daily',
  scheduled_days smallint[] not null default array[1,2,3,4,5,6,7]::smallint[],
  target_label text,
  target_minutes integer,
  start_date date not null default current_date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint personal_habits_name_check
    check (btrim(name) <> '' and char_length(btrim(name)) <= 120),
  constraint personal_habits_icon_key_check
    check (btrim(icon_key) <> '' and char_length(btrim(icon_key)) <= 40),
  constraint personal_habits_color_hex_check
    check (color_hex ~ '^#[0-9A-Fa-f]{6}$'),
  constraint personal_habits_frequency_type_check
    check (frequency_type in ('daily', 'weekly', 'custom')),
  constraint personal_habits_scheduled_days_check
    check (
      cardinality(scheduled_days) between 1 and 7
      and scheduled_days <@ array[1,2,3,4,5,6,7]::smallint[]
    ),
  constraint personal_habits_target_label_check
    check (target_label is null or char_length(btrim(target_label)) <= 60),
  constraint personal_habits_target_minutes_check
    check (target_minutes is null or (target_minutes >= 0 and target_minutes <= 1440))
);

comment on table public.personal_habits is
  'Owner personal habits. Permanently non-deletable once created.';

create index if not exists personal_habits_owner_created_idx
  on public.personal_habits (owner_id, created_at asc);

-- 2. personal_habit_completions table ----------------------------------------
create table if not exists public.personal_habit_completions (
  id uuid primary key default gen_random_uuid(),
  habit_id uuid not null references public.personal_habits(id) on delete cascade,
  owner_id uuid not null default public.current_app_user_id()
    references public.users(id) on delete cascade,
  completed_on date not null default current_date,
  duration_minutes integer not null default 0,
  xp_earned integer not null default 50,
  created_at timestamptz not null default now(),
  constraint personal_habit_completions_habit_date_unique
    unique (habit_id, completed_on),
  constraint personal_habit_completions_duration_check
    check (duration_minutes between 0 and 1440),
  constraint personal_habit_completions_xp_check
    check (xp_earned between 0 and 500)
);

comment on table public.personal_habit_completions is
  'Daily check-in completion log entries for personal habits.';

create index if not exists personal_habit_completions_owner_date_idx
  on public.personal_habit_completions (owner_id, completed_on desc);

create index if not exists personal_habit_completions_habit_date_idx
  on public.personal_habit_completions (habit_id, completed_on desc);

-- 3. Sanitize, immutability & non-deletable triggers -------------------------
create or replace function public.handle_before_write_personal_habit()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_days smallint[];
begin
  if tg_op = 'INSERT' then
    if new.owner_id is null then
      new.owner_id := public.current_app_user_id();
    end if;
    new.created_at := coalesce(new.created_at, now());
  elsif tg_op = 'UPDATE' then
    if new.owner_id is distinct from old.owner_id then
      raise exception 'HABIT_OWNER_IMMUTABLE: Cannot reassign habit owner.'
        using errcode = '42501';
    end if;
    new.created_at := old.created_at;
  end if;

  new.name := btrim(coalesce(new.name, ''));
  new.icon_key := lower(btrim(coalesce(new.icon_key, 'book')));
  new.frequency_type := lower(btrim(coalesce(new.frequency_type, 'daily')));
  if new.target_label is not null then
    new.target_label := nullif(btrim(new.target_label), '');
  end if;

  if new.frequency_type = 'daily' then
    new.scheduled_days := array[1,2,3,4,5,6,7]::smallint[];
  else
    select coalesce(array_agg(distinct d order by d), array[]::smallint[])
      into v_days
      from unnest(coalesce(new.scheduled_days, array[]::smallint[])) as d
     where d between 1 and 7;
    if cardinality(v_days) = 0 then
      raise exception 'INVALID_SCHEDULED_DAYS: At least one day must be selected.'
        using errcode = '22023';
    end if;
    new.scheduled_days := v_days;
  end if;

  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists trg_personal_habits_before_write on public.personal_habits;
create trigger trg_personal_habits_before_write
  before insert or update on public.personal_habits
  for each row
  execute function public.handle_before_write_personal_habit();

create or replace function public.handle_prevent_personal_habit_delete()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  -- Allow cascade deletion only if the parent user account itself is being deleted
  if not exists (select 1 from public.users u where u.id = old.owner_id) then
    return old;
  end if;

  raise exception 'HABIT_DELETE_FORBIDDEN: Once created, habits cannot be deleted.'
    using errcode = '42501';
end;
$$;

revoke all on function public.handle_prevent_personal_habit_delete() from public, anon, authenticated;

drop trigger if exists trg_personal_habits_prevent_delete on public.personal_habits;
create trigger trg_personal_habits_prevent_delete
  before delete on public.personal_habits
  for each row
  execute function public.handle_prevent_personal_habit_delete();

-- 4. Row-Level Security & Least-Privilege Grants -----------------------------
alter table public.personal_habits enable row level security;
alter table public.personal_habits force row level security;

alter table public.personal_habit_completions enable row level security;
alter table public.personal_habit_completions force row level security;

-- Least privilege: explicitly NO DELETE grant on personal_habits
revoke all on table public.personal_habits from public, anon, authenticated;
grant select, insert, update on table public.personal_habits to authenticated;

revoke all on table public.personal_habit_completions from public, anon, authenticated;
grant select, insert, update, delete on table public.personal_habit_completions to authenticated;

-- RLS policies for personal_habits (owner-only, no DELETE policy)
drop policy if exists personal_habits_select_own on public.personal_habits;
create policy personal_habits_select_own
  on public.personal_habits
  for select
  to authenticated
  using (
    owner_id = (select public.current_app_user_id())
    and exists (
      select 1 from public.users u
      where u.id = owner_id and lower(coalesce(u.role, '')) = 'owner'
    )
  );

drop policy if exists personal_habits_insert_own on public.personal_habits;
create policy personal_habits_insert_own
  on public.personal_habits
  for insert
  to authenticated
  with check (
    owner_id = (select public.current_app_user_id())
    and exists (
      select 1 from public.users u
      where u.id = owner_id and lower(coalesce(u.role, '')) = 'owner'
    )
  );

drop policy if exists personal_habits_update_own on public.personal_habits;
create policy personal_habits_update_own
  on public.personal_habits
  for update
  to authenticated
  using (
    owner_id = (select public.current_app_user_id())
    and exists (
      select 1 from public.users u
      where u.id = owner_id and lower(coalesce(u.role, '')) = 'owner'
    )
  )
  with check (
    owner_id = (select public.current_app_user_id())
    and exists (
      select 1 from public.users u
      where u.id = owner_id and lower(coalesce(u.role, '')) = 'owner'
    )
  );

drop policy if exists personal_habits_deny_delete on public.personal_habits;
create policy personal_habits_deny_delete
  on public.personal_habits
  as restrictive
  for delete
  to authenticated
  using (false);

-- RLS policies for personal_habit_completions
drop policy if exists personal_habit_completions_select_own on public.personal_habit_completions;
create policy personal_habit_completions_select_own
  on public.personal_habit_completions
  for select
  to authenticated
  using (owner_id = (select public.current_app_user_id()));

drop policy if exists personal_habit_completions_insert_own on public.personal_habit_completions;
create policy personal_habit_completions_insert_own
  on public.personal_habit_completions
  for insert
  to authenticated
  with check (
    owner_id = (select public.current_app_user_id())
    and completed_on <= (current_date + 1)
    and exists (
      select 1 from public.personal_habits h
      where h.id = habit_id
        and h.owner_id = (select public.current_app_user_id())
    )
  );

drop policy if exists personal_habit_completions_update_own on public.personal_habit_completions;
create policy personal_habit_completions_update_own
  on public.personal_habit_completions
  for update
  to authenticated
  using (owner_id = (select public.current_app_user_id()))
  with check (
    owner_id = (select public.current_app_user_id())
    and exists (
      select 1 from public.personal_habits h
      where h.id = habit_id
        and h.owner_id = (select public.current_app_user_id())
    )
  );

drop policy if exists personal_habit_completions_delete_own on public.personal_habit_completions;
create policy personal_habit_completions_delete_own
  on public.personal_habit_completions
  for delete
  to authenticated
  using (owner_id = (select public.current_app_user_id()));

-- 5. Atomic Toggle Completion RPC (SECURITY INVOKER) -------------------------
create or replace function public.toggle_personal_habit_completion(
  p_habit_id uuid,
  p_completed_on date default current_date
)
returns jsonb
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_owner uuid;
  v_habit record;
  v_deleted_id uuid;
  v_inserted record;
  v_duration int;
begin
  if auth.uid() is null then
    raise exception 'NOT_AUTHENTICATED: Please sign in to track habits.'
      using errcode = '28000';
  end if;

  v_owner := public.current_app_user_id();
  if v_owner is null then
    raise exception 'PROFILE_NOT_FOUND: User profile not found.'
      using errcode = '28000';
  end if;

  if p_completed_on > (current_date + 1) then
    raise exception 'FUTURE_DATE_FORBIDDEN: Cannot complete a habit for a future date.'
      using errcode = '22023';
  end if;

  select h.id, h.owner_id, h.target_minutes
    into v_habit
    from public.personal_habits h
   where h.id = p_habit_id
     and h.owner_id = v_owner;

  if v_habit.id is null then
    raise exception 'HABIT_NOT_FOUND: Habit does not exist or access is denied.'
      using errcode = '42501';
  end if;

  delete from public.personal_habit_completions c
   where c.habit_id = p_habit_id
     and c.owner_id = v_owner
     and c.completed_on = p_completed_on
  returning c.id into v_deleted_id;

  if v_deleted_id is not null then
    return jsonb_build_object(
      'habit_id', p_habit_id,
      'completed_on', to_char(p_completed_on, 'YYYY-MM-DD'),
      'is_completed', false
    );
  end if;

  v_duration := greatest(coalesce(v_habit.target_minutes, 0), 0);

  insert into public.personal_habit_completions (
    habit_id,
    owner_id,
    completed_on,
    duration_minutes,
    xp_earned
  ) values (
    p_habit_id,
    v_owner,
    p_completed_on,
    v_duration,
    50
  )
  returning id, xp_earned, duration_minutes into v_inserted;

  return jsonb_build_object(
    'id', v_inserted.id,
    'habit_id', p_habit_id,
    'completed_on', to_char(p_completed_on, 'YYYY-MM-DD'),
    'is_completed', true,
    'xp_earned', v_inserted.xp_earned,
    'duration_minutes', v_inserted.duration_minutes
  );
end;
$$;

revoke all on function public.toggle_personal_habit_completion(uuid, date) from public, anon;
grant execute on function public.toggle_personal_habit_completion(uuid, date) to authenticated;
