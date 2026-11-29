begin;
create table if not exists public.weight_entries (
 user_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
 measured_on date not null, kg numeric(5,2) not null check (kg between 40 and 150),
 primary key (user_id, measured_on)
);
create table if not exists public.lab_settings (
 user_id uuid primary key references auth.users(id) on delete cascade default auth.uid(),
 ftp integer not null default 198 check (ftp between 50 and 600),
 goal_kg numeric(5,2) not null default 78 check (goal_kg between 40 and 150),
 weekly_hours integer not null default 4 check (weekly_hours between 3 and 5),
 milestones jsonb not null default '[]'::jsonb
);
create table if not exists public.lab_records (
 user_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
 category text not null check(category in ('training','activity','bike','service','nutrition','note')),
 record_id text not null,
 payload jsonb not null check(jsonb_typeof(payload)='object'),
 updated_at timestamptz not null default now(),
 primary key(user_id,category,record_id)
);
alter table public.weight_entries enable row level security;
alter table public.lab_settings enable row level security;
alter table public.lab_records enable row level security;
do $$ declare t text; begin
 foreach t in array array['weight_entries','lab_settings','lab_records'] loop
 execute format('revoke all on public.%I from anon, public',t);
 execute format('grant select, insert, update, delete on public.%I to authenticated',t);
 execute format('drop policy if exists own_rows on public.%I',t);
 execute format('create policy own_rows on public.%I for all to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id)',t);
 end loop;
end $$;
commit;
