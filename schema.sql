-- Spark dating app starter schema. Intended for adult users (18+).
create extension if not exists pgcrypto;
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 display_name text not null,
 age int not null check(age >= 18 and age <= 120),
 city text,
 bio text,
 photo_url text,
 interests text[] not null default '{}',
 is_visible boolean not null default true,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.likes (
 from_user uuid not null references public.profiles(id) on delete cascade,
 to_user uuid not null references public.profiles(id) on delete cascade,
 kind text not null default 'like' check(kind in ('like','superlike')),
 created_at timestamptz not null default now(), primary key(from_user,to_user), check(from_user <> to_user)
);
create table if not exists public.matches (
 id uuid primary key default gen_random_uuid(),
 user_a uuid not null references public.profiles(id) on delete cascade,
 user_b uuid not null references public.profiles(id) on delete cascade,
 created_at timestamptz not null default now(), unique(user_a,user_b), check(user_a <> user_b)
);
create table if not exists public.messages (
 id uuid primary key default gen_random_uuid(),
 match_id uuid not null references public.matches(id) on delete cascade,
 sender_id uuid not null references public.profiles(id) on delete cascade,
 body text not null check(length(body) between 1 and 4000), created_at timestamptz not null default now()
);
create table if not exists public.blocks (
 blocker_id uuid not null references public.profiles(id) on delete cascade,
 blocked_id uuid not null references public.profiles(id) on delete cascade,
 created_at timestamptz not null default now(), primary key(blocker_id,blocked_id), check(blocker_id <> blocked_id)
);
create table if not exists public.reports (
 id uuid primary key default gen_random_uuid(),
 reporter_id uuid not null references public.profiles(id) on delete cascade,
 reported_user_id uuid not null references public.profiles(id) on delete cascade,
 reason text not null check(length(reason) between 3 and 2000),
 status text not null default 'open' check(status in ('open','reviewing','resolved','dismissed')),
 created_at timestamptz not null default now()
);
create or replace function public.create_match_on_mutual_like() returns trigger language plpgsql security definer set search_path=public as $$
declare mutual boolean; a uuid; b uuid;
begin
 select exists(select 1 from public.likes where from_user=new.to_user and to_user=new.from_user and kind in ('like','superlike')) into mutual;
 if mutual then
  if new.from_user < new.to_user then a:=new.from_user;b:=new.to_user; else a:=new.to_user;b:=new.from_user; end if;
  insert into public.matches(user_a,user_b) values(a,b) on conflict(user_a,user_b) do nothing;
 end if;
 return new;
end $$;
drop trigger if exists mutual_like_match on public.likes;
create trigger mutual_like_match after insert or update on public.likes for each row execute function public.create_match_on_mutual_like();
-- RLS policies
alter table public.profiles enable row level security;
alter table public.likes enable row level security;
alter table public.matches enable row level security;
alter table public.messages enable row level security;
alter table public.blocks enable row level security;
alter table public.reports enable row level security;
create policy "profile read authenticated" on public.profiles for select to authenticated using (is_visible=true or id=auth.uid());
create policy "profile insert own" on public.profiles for insert to authenticated with check (id=auth.uid() and age>=18);
create policy "profile update own" on public.profiles for update to authenticated using(id=auth.uid()) with check(id=auth.uid() and age>=18);
create policy "like create own" on public.likes for insert to authenticated with check(from_user=auth.uid() and to_user<>auth.uid() and not exists(select 1 from public.blocks b where (b.blocker_id=auth.uid() and b.blocked_id=to_user) or (b.blocker_id=to_user and b.blocked_id=auth.uid())));
create policy "likes visible to recipient or sender" on public.likes for select to authenticated using(from_user=auth.uid() or to_user=auth.uid());
create policy "likes update own" on public.likes for update to authenticated using(from_user=auth.uid()) with check(from_user=auth.uid());
create policy "match participants read" on public.matches for select to authenticated using(user_a=auth.uid() or user_b=auth.uid());
create policy "match participants message read" on public.messages for select to authenticated using(exists(select 1 from public.matches m where m.id=match_id and (m.user_a=auth.uid() or m.user_b=auth.uid())) and not exists(select 1 from public.blocks b where (b.blocker_id=auth.uid() and b.blocked_id=(select case when m.user_a=auth.uid() then m.user_b else m.user_a end from public.matches m where m.id=match_id))));
create policy "match participants send message" on public.messages for insert to authenticated with check(sender_id=auth.uid() and exists(select 1 from public.matches m where m.id=match_id and (m.user_a=auth.uid() or m.user_b=auth.uid())) and not exists(select 1 from public.blocks b where (b.blocker_id=auth.uid() and b.blocked_id=(select case when m.user_a=auth.uid() then m.user_b else m.user_a end from public.matches m where m.id=match_id)));
create policy "block manage own" on public.blocks for all to authenticated using(blocker_id=auth.uid()) with check(blocker_id=auth.uid());
create policy "report submit own" on public.reports for insert to authenticated with check(reporter_id=auth.uid() and reported_user_id<>auth.uid());
create policy "report read own" on public.reports for select to authenticated using(reporter_id=auth.uid());
-- Enable Realtime for messages in Supabase Dashboard (Database > Publications).
