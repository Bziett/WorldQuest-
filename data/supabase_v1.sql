-- WordQuest Supabase v1 schema (free-tier friendly)
-- Run in Supabase SQL Editor.

create extension if not exists pgcrypto;

-- ----------
-- Tables
-- ----------
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null,
  avatar_url text,
  level integer not null default 1,
  xp_total integer not null default 0,
  streak_days integer not null default 0,
  coins integer not null default 0,
  gems integer not null default 0,
  total_score integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  name text not null,
  description text,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.difficulty_levels (
  id smallint primary key,
  code text not null unique,
  name text not null,
  weight integer not null default 1
);

create table if not exists public.worlds (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  name text not null,
  order_index integer not null default 0,
  theme_key text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.nodes (
  id uuid primary key default gen_random_uuid(),
  world_id uuid not null references public.worlds(id) on delete cascade,
  node_type text not null,
  order_index integer not null,
  unlock_level integer not null default 1,
  title text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint nodes_node_type_check check (node_type in ('battle', 'boss')),
  unique (world_id, order_index)
);

create table if not exists public.questions (
  id uuid primary key default gen_random_uuid(),
  category_id uuid not null references public.categories(id) on delete restrict,
  difficulty_id smallint not null references public.difficulty_levels(id) on delete restrict,
  world_id uuid references public.worlds(id) on delete set null,
  node_id uuid references public.nodes(id) on delete set null,
  mode text,
  clue text not null,
  answer text not null,
  answer_normalized text not null,
  payload_json jsonb,
  explanation text,
  language_code text not null default 'en',
  source text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.game_sessions (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles(id) on delete cascade,
  mode text not null,
  world_id uuid references public.worlds(id) on delete set null,
  node_id uuid references public.nodes(id) on delete set null,
  category_id uuid references public.categories(id) on delete set null,
  difficulty_id smallint references public.difficulty_levels(id) on delete set null,
  started_at timestamptz not null default now(),
  ended_at timestamptz,
  score integer not null default 0,
  correct_count integer not null default 0,
  wrong_count integer not null default 0,
  skipped_count integer not null default 0,
  status text not null default 'in_progress',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.session_questions (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references public.game_sessions(id) on delete cascade,
  question_id uuid not null references public.questions(id) on delete restrict,
  question_order integer not null,
  shown_at timestamptz not null default now(),
  answered_at timestamptz,
  is_skipped boolean not null default false,
  unique(session_id, question_order)
);

create table if not exists public.answers (
  id uuid primary key default gen_random_uuid(),
  session_question_id uuid not null unique references public.session_questions(id) on delete cascade,
  profile_id uuid not null references public.profiles(id) on delete cascade,
  raw_answer text not null,
  answers_json jsonb,
  normalized_answer text not null,
  is_correct boolean not null,
  score_delta integer not null default 0,
  answered_at timestamptz not null default now()
);

create table if not exists public.progression (
  profile_id uuid not null references public.profiles(id) on delete cascade,
  world_id uuid not null references public.worlds(id) on delete cascade,
  last_node_id uuid references public.nodes(id) on delete set null,
  world_state text not null default 'locked',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (profile_id, world_id),
  constraint progression_world_state_check check (
    world_state in ('locked', 'active', 'legacy')
  )
);

create table if not exists public.daily_speedrun (
  profile_id uuid not null references public.profiles(id) on delete cascade,
  date_key date not null,
  best_score integer not null default 0,
  gems_earned integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (profile_id, date_key)
);

create table if not exists public.items (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  name text not null,
  description text,
  item_type text not null,
  price_coins integer not null default 0,
  price_gems integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint items_type_check check (
    item_type in ('booster', 'cosmetic', 'powerup')
  )
);

create table if not exists public.inventory (
  profile_id uuid not null references public.profiles(id) on delete cascade,
  item_id uuid not null references public.items(id) on delete cascade,
  quantity integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (profile_id, item_id)
);

-- ----------
-- Safe column adds (for reruns)
-- ----------
alter table public.profiles
  add column if not exists level integer not null default 1;
alter table public.profiles
  add column if not exists xp_total integer not null default 0;
alter table public.profiles
  add column if not exists streak_days integer not null default 0;
alter table public.profiles
  add column if not exists coins integer not null default 0;
alter table public.profiles
  add column if not exists gems integer not null default 0;
alter table public.daily_speedrun
  add column if not exists attempts_count integer not null default 0;

-- Keep stored levels aligned with the app rule: 500 total XP per level.
update public.profiles
set level = 1 + greatest(xp_total, 0) / 500
where level <> 1 + greatest(xp_total, 0) / 500;

alter table public.questions
  add column if not exists world_id uuid references public.worlds(id) on delete set null;
alter table public.questions
  add column if not exists node_id uuid references public.nodes(id) on delete set null;
alter table public.questions
  add column if not exists mode text;
alter table public.questions
  add column if not exists payload_json jsonb;

alter table public.game_sessions
  add column if not exists world_id uuid references public.worlds(id) on delete set null;
alter table public.game_sessions
  add column if not exists node_id uuid references public.nodes(id) on delete set null;

-- ----------
-- Legacy cleanup (safe for reruns)
-- ----------
alter table public.profiles
  drop column if exists current_streak;
alter table public.profiles
  drop column if exists best_streak;

drop table if exists public.question_tags;
drop table if exists public.tags;
drop table if exists public.daily_stats;

-- ----------
-- Indexes
-- ----------
create index if not exists idx_questions_category_active
  on public.questions(category_id, is_active);

create index if not exists idx_questions_difficulty_active
  on public.questions(difficulty_id, is_active);

create index if not exists idx_questions_lang_active
  on public.questions(language_code, is_active);

create index if not exists idx_questions_world_mode
  on public.questions(world_id, mode, is_active);

create index if not exists idx_questions_node_mode
  on public.questions(node_id, mode, is_active);

create index if not exists idx_worlds_order
  on public.worlds(order_index);

create index if not exists idx_nodes_world_order
  on public.nodes(world_id, order_index);

create index if not exists idx_nodes_world_type
  on public.nodes(world_id, node_type);

create index if not exists idx_sessions_profile_started
  on public.game_sessions(profile_id, started_at desc);

create index if not exists idx_sessions_status
  on public.game_sessions(status);

create index if not exists idx_sessions_world_started
  on public.game_sessions(world_id, started_at desc);

create index if not exists idx_session_questions_session_order
  on public.session_questions(session_id, question_order);

create index if not exists idx_answers_profile_time
  on public.answers(profile_id, answered_at desc);

create index if not exists idx_progression_state
  on public.progression(profile_id, world_state);

create index if not exists idx_daily_speedrun_profile_date
  on public.daily_speedrun(profile_id, date_key desc);

create index if not exists idx_items_type_active
  on public.items(item_type, is_active);

create index if not exists idx_inventory_profile
  on public.inventory(profile_id);

-- ----------
-- Trigger helpers
-- ----------
create or replace function public.set_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

drop trigger if exists trg_profiles_updated_at on public.profiles;
create trigger trg_profiles_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

drop trigger if exists trg_categories_updated_at on public.categories;
create trigger trg_categories_updated_at
before update on public.categories
for each row execute function public.set_updated_at();

drop trigger if exists trg_questions_updated_at on public.questions;
create trigger trg_questions_updated_at
before update on public.questions
for each row execute function public.set_updated_at();

drop trigger if exists trg_game_sessions_updated_at on public.game_sessions;
create trigger trg_game_sessions_updated_at
before update on public.game_sessions
for each row execute function public.set_updated_at();

drop trigger if exists trg_worlds_updated_at on public.worlds;
create trigger trg_worlds_updated_at
before update on public.worlds
for each row execute function public.set_updated_at();

drop trigger if exists trg_nodes_updated_at on public.nodes;
create trigger trg_nodes_updated_at
before update on public.nodes
for each row execute function public.set_updated_at();

drop trigger if exists trg_progression_updated_at on public.progression;
create trigger trg_progression_updated_at
before update on public.progression
for each row execute function public.set_updated_at();

drop trigger if exists trg_daily_speedrun_updated_at on public.daily_speedrun;
create trigger trg_daily_speedrun_updated_at
before update on public.daily_speedrun
for each row execute function public.set_updated_at();

drop trigger if exists trg_items_updated_at on public.items;
create trigger trg_items_updated_at
before update on public.items
for each row execute function public.set_updated_at();

drop trigger if exists trg_inventory_updated_at on public.inventory;
create trigger trg_inventory_updated_at
before update on public.inventory
for each row execute function public.set_updated_at();

-- ----------
-- Normalize helpers
-- ----------
create or replace function public.normalize_text(input text)
returns text as $$
begin
  return lower(trim(regexp_replace(input, '\s+', ' ', 'g')));
end;
$$ language plpgsql immutable;

create or replace function public.set_question_answer_normalized()
returns trigger as $$
begin
  new.answer_normalized = public.normalize_text(new.answer);
  return new;
end;
$$ language plpgsql;

drop trigger if exists trg_questions_normalize_answer on public.questions;
create trigger trg_questions_normalize_answer
before insert or update of answer on public.questions
for each row execute function public.set_question_answer_normalized();

update public.questions
set answer_normalized = public.normalize_text(answer)
where answer_normalized is distinct from public.normalize_text(answer);

-- ----------
-- Constraints
-- ----------
alter table public.questions
  drop constraint if exists questions_mode_check;

alter table public.questions
  add constraint questions_mode_check
  check (
    mode in ('battle', 'boss', 'speed')
  );

alter table public.game_sessions
  drop constraint if exists game_sessions_mode_check;

alter table public.game_sessions
  add constraint game_sessions_mode_check
  check (
    mode in ('battle', 'boss', 'speed')
  );

alter table public.questions
  drop constraint if exists questions_payload_json_check;

alter table public.questions
  add constraint questions_payload_json_check
  check (
    payload_json is null
    or jsonb_typeof(payload_json) = 'object'
  );

alter table public.questions
  drop constraint if exists questions_choices_check;

alter table public.questions
  add constraint questions_choices_check
  check (
    payload_json is null
    or not (payload_json ? 'choices')
    or jsonb_typeof(payload_json -> 'choices') = 'array'
  );

-- ----------
-- RLS
-- ----------
alter table public.profiles enable row level security;
alter table public.game_sessions enable row level security;
alter table public.session_questions enable row level security;
alter table public.answers enable row level security;
alter table public.progression enable row level security;
alter table public.daily_speedrun enable row level security;
alter table public.items enable row level security;
alter table public.inventory enable row level security;

-- Public read for static catalog tables
alter table public.categories enable row level security;
alter table public.difficulty_levels enable row level security;
alter table public.questions enable row level security;
alter table public.worlds enable row level security;
alter table public.nodes enable row level security;

-- profiles: user can only access own row
drop policy if exists "profiles_select_own" on public.profiles;
create policy "profiles_select_own"
on public.profiles for select
using (auth.uid() = id);

drop policy if exists "profiles_insert_own" on public.profiles;
create policy "profiles_insert_own"
on public.profiles for insert
with check (auth.uid() = id);

drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_update_own"
on public.profiles for update
using (auth.uid() = id)
with check (auth.uid() = id);

-- sessions: user can only access own sessions
drop policy if exists "sessions_select_own" on public.game_sessions;
create policy "sessions_select_own"
on public.game_sessions for select
using (auth.uid() = profile_id);

drop policy if exists "sessions_insert_own" on public.game_sessions;
create policy "sessions_insert_own"
on public.game_sessions for insert
with check (auth.uid() = profile_id);

drop policy if exists "sessions_update_own" on public.game_sessions;
create policy "sessions_update_own"
on public.game_sessions for update
using (auth.uid() = profile_id)
with check (auth.uid() = profile_id);

drop policy if exists "sessions_delete_own" on public.game_sessions;
create policy "sessions_delete_own"
on public.game_sessions for delete
using (auth.uid() = profile_id);

-- session_questions follows parent session ownership
drop policy if exists "session_questions_all_own" on public.session_questions;
create policy "session_questions_all_own"
on public.session_questions for all
using (
  exists (
    select 1 from public.game_sessions gs
    where gs.id = session_questions.session_id
      and gs.profile_id = auth.uid()
  )
)
with check (
  exists (
    select 1 from public.game_sessions gs
    where gs.id = session_questions.session_id
      and gs.profile_id = auth.uid()
  )
);

-- answers ownership by profile
drop policy if exists "answers_all_own" on public.answers;
create policy "answers_all_own"
on public.answers for all
using (auth.uid() = profile_id)
with check (auth.uid() = profile_id);

-- progression ownership by profile
drop policy if exists "progression_all_own" on public.progression;
create policy "progression_all_own"
on public.progression for all
using (auth.uid() = profile_id)
with check (auth.uid() = profile_id);

-- daily_speedrun ownership by profile
drop policy if exists "daily_speedrun_all_own" on public.daily_speedrun;
create policy "daily_speedrun_all_own"
on public.daily_speedrun for all
using (auth.uid() = profile_id)
with check (auth.uid() = profile_id);

-- inventory ownership by profile
drop policy if exists "inventory_all_own" on public.inventory;
create policy "inventory_all_own"
on public.inventory for all
using (auth.uid() = profile_id)
with check (auth.uid() = profile_id);

-- Catalog tables are readable by all authenticated users
drop policy if exists "categories_read_auth" on public.categories;
create policy "categories_read_auth"
on public.categories for select
using (auth.role() = 'authenticated');

drop policy if exists "difficulty_read_auth" on public.difficulty_levels;
create policy "difficulty_read_auth"
on public.difficulty_levels for select
using (auth.role() = 'authenticated');

drop policy if exists "questions_read_auth" on public.questions;
create policy "questions_read_auth"
on public.questions for select
using (auth.role() = 'authenticated');

drop policy if exists "worlds_read_auth" on public.worlds;
create policy "worlds_read_auth"
on public.worlds for select
using (auth.role() = 'authenticated');

drop policy if exists "nodes_read_auth" on public.nodes;
create policy "nodes_read_auth"
on public.nodes for select
using (auth.role() = 'authenticated');

drop policy if exists "items_read_auth" on public.items;
create policy "items_read_auth"
on public.items for select
using (auth.role() = 'authenticated');

-- ----------
-- Grants (API roles)
-- ----------
grant usage on schema public to anon, authenticated;

grant select on public.worlds to authenticated;
grant select on public.nodes to authenticated;
grant select on public.categories to authenticated;
grant select on public.difficulty_levels to authenticated;
grant select on public.questions to authenticated;
grant select on public.items to authenticated;

grant select, insert, update on public.profiles to authenticated;
grant select, insert, update on public.progression to authenticated;
grant select, insert, update, delete on public.game_sessions to authenticated;
grant select, insert, update on public.session_questions to authenticated;
grant select, insert, update on public.answers to authenticated;
grant select, insert, update on public.daily_speedrun to authenticated;
grant select, insert, update on public.inventory to authenticated;

-- ----------
-- Economy helpers
-- ----------
create or replace function public.purchase_item(target_item_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  buyer_id uuid := auth.uid();
  shop_item public.items%rowtype;
  current_coins integer;
  current_gems integer;
begin
  if buyer_id is null then
    raise exception 'not_authenticated';
  end if;

  select *
  into shop_item
  from public.items
  where id = target_item_id
    and is_active = true;

  if not found then
    raise exception 'item_not_available';
  end if;

  select coins, gems
  into current_coins, current_gems
  from public.profiles
  where id = buyer_id
  for update;

  if not found then
    raise exception 'profile_not_found';
  end if;

  if current_coins < shop_item.price_coins then
    raise exception 'insufficient_coins';
  end if;

  if current_gems < shop_item.price_gems then
    raise exception 'insufficient_gems';
  end if;

  update public.profiles
  set coins = coins - shop_item.price_coins,
      gems = gems - shop_item.price_gems
  where id = buyer_id;

  insert into public.inventory (profile_id, item_id, quantity)
  values (buyer_id, shop_item.id, 1)
  on conflict (profile_id, item_id)
  do update set quantity = public.inventory.quantity + 1,
                updated_at = now();
end;
$$;

grant execute on function public.purchase_item(uuid) to authenticated;

-- ----------
-- Seed data
-- ----------
-- Moved to supabase_v1_seed.sql. Run it after this schema script.

-- ----------
-- Auto create profile when user signs up
-- ----------
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, display_name)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'display_name', 'Player')
  )
  on conflict (id) do nothing;

  insert into public.progression (profile_id, world_id, world_state)
  select new.id,
         w.id,
         case when w.id = first_world.id then 'active' else 'locked' end
  from public.worlds w
  left join lateral (
    select id
    from public.worlds
    where is_active = true
    order by order_index asc
    limit 1
  ) first_world on true
  where w.is_active = true
  on conflict (profile_id, world_id) do nothing;

  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();
