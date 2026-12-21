-- Pega esto en Supabase → SQL Editor → New query → Run

create table if not exists public.items (
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  id text not null,
  data jsonb,
  deleted boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);
create index if not exists items_user_updated on public.items (user_id, updated_at);

create table if not exists public.shared (
  user_id uuid primary key default auth.uid() references auth.users on delete cascade,
  name text,
  secs jsonb,
  busy jsonb,
  allowed text[] not null default '{}',
  updated_at timestamptz not null default now()
);

create or replace function public.touch() returns trigger language plpgsql as $$
begin new.updated_at := clock_timestamp(); return new; end $$;

drop trigger if exists items_touch on public.items;
create trigger items_touch before insert or update on public.items for each row execute function public.touch();
drop trigger if exists shared_touch on public.shared;
create trigger shared_touch before insert or update on public.shared for each row execute function public.touch();

alter table public.items enable row level security;
alter table public.shared enable row level security;

drop policy if exists "own items" on public.items;
create policy "own items" on public.items for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "own share" on public.shared;
create policy "own share" on public.shared for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "friends read share" on public.shared;
create policy "friends read share" on public.shared for select to authenticated
  using (lower(auth.jwt() ->> 'email') = any (allowed));
