-- Study questionnaire results. Shared Supabase project; table prefixed study_.
-- Re-runnable. Anyone with the page can add a result; only the owner can read them.

create table if not exists study_responses (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  name text not null check (char_length(name) between 1 and 40),
  payload jsonb not null check (pg_column_size(payload) < 20000)
);
alter table study_responses enable row level security;

drop policy if exists study_responses_insert on study_responses;
create policy study_responses_insert on study_responses for insert to anon, authenticated with check (true);

drop policy if exists study_responses_owner_read on study_responses;
create policy study_responses_owner_read on study_responses for select to authenticated
  using (exists (select 1 from pf_members where user_id = auth.uid() and role = 'owner'));

grant insert on study_responses to anon, authenticated;
grant select on study_responses to authenticated;
