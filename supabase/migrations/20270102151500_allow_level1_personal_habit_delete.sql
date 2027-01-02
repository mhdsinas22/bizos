-- Allow deleting personal habits ONLY while at Level 1 (Starter: < 300 XP and < 3 active streak days).
-- Habits at Level 2 or higher remain locked against deletion to preserve streak integrity.

grant delete on table public.personal_habits to authenticated;

drop policy if exists personal_habits_deny_delete on public.personal_habits;

create or replace function public.handle_prevent_personal_habit_delete()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_caller_uid uuid;
  v_is_owner boolean;
  v_raw_xp integer := 0;
  v_min_completed date;
  v_start_scan date;
  v_cursor date;
  v_current_streak integer := 0;
  v_is_done boolean;
  v_is_scheduled boolean;
  v_total_xp integer := 0;
begin
  -- 1. Allow cascade deletion if the parent user account itself is being deleted
  if not exists (select 1 from public.users u where u.id = old.owner_id) then
    return old;
  end if;

  -- 2. Enforce strict owner check for authenticated client requests
  v_caller_uid := auth.uid();
  if v_caller_uid is not null then
    select exists (
      select 1
      from public.users u
      where u.id = old.owner_id
        and (
          u.auth_user_id = v_caller_uid
          or lower(coalesce(u.email, '')) = lower(coalesce(auth.jwt() ->> 'email', ''))
        )
    ) into v_is_owner;

    if not coalesce(v_is_owner, false) then
      raise exception 'HABIT_DELETE_FORBIDDEN: You can only delete your own habits.'
        using errcode = '42501';
    end if;
  end if;

  -- 3. Calculate raw XP and earliest completion date for this habit
  select coalesce(sum(case when c.xp_earned > 0 then c.xp_earned else 50 end), 0),
         min(c.completed_on)
    into v_raw_xp, v_min_completed
    from public.personal_habit_completions c
   where c.habit_id = old.id;

  -- 4. Compute current streak backwards from current_date (matching HabitAnalyticsCalculator)
  if v_min_completed is not null then
    v_start_scan := least(old.start_date, v_min_completed);
    v_cursor := current_date;

    while v_cursor >= v_start_scan loop
      select exists (
        select 1
        from public.personal_habit_completions c
        where c.habit_id = old.id
          and c.completed_on = v_cursor
      ) into v_is_done;

      v_is_scheduled := (
        old.frequency_type = 'daily'
        or (extract(isodow from v_cursor)::smallint = any(old.scheduled_days))
      );

      if v_is_done then
        v_current_streak := v_current_streak + 1;
      elsif v_cursor = current_date then
        -- Not completed yet today; continue checking from yesterday
        null;
      elsif v_is_scheduled then
        exit;
      end if;

      v_cursor := v_cursor - 1;
    end loop;
  end if;

  v_total_xp := v_raw_xp + (v_current_streak * 25);

  -- Level 2 starts at 300 XP or 3 streak days
  if v_total_xp >= 300 or v_current_streak >= 3 then
    raise exception 'HABIT_LEVEL_LOCKED: Only Level 1 (Starter) habits under 300 XP can be deleted.'
      using errcode = '42501';
  end if;

  return old;
end;
$$;

revoke all on function public.handle_prevent_personal_habit_delete() from public, anon, authenticated;

drop trigger if exists trg_personal_habits_prevent_delete on public.personal_habits;
create trigger trg_personal_habits_prevent_delete
  before delete on public.personal_habits
  for each row
  execute function public.handle_prevent_personal_habit_delete();

comment on table public.personal_habits is
  'Owner personal habits. Deletable at Level 1 (Starter, < 300 XP); locked from Level 2 onwards.';
