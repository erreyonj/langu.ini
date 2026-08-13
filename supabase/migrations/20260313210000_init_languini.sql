-- langu.ini initial schema (single-user prototype)
-- Apply in your Supabase SQL editor or via CLI: supabase db push

create extension if not exists "pgcrypto";

create table if not exists public.vocab_items (
  id uuid primary key default gen_random_uuid(),
  word text not null,
  gloss_en text not null,
  pos text not null default 'noun',
  tags text[] not null default '{}',
  difficulty int not null default 0,
  example text,
  created_at timestamptz not null default now()
);

create table if not exists public.verbs (
  id uuid primary key default gen_random_uuid(),
  infinitive text not null unique,
  gloss_en text not null,
  irregular boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.verb_conjugations (
  id uuid primary key default gen_random_uuid(),
  verb_id uuid not null references public.verbs(id) on delete cascade,
  tense text not null,
  person text not null,
  form text not null,
  unique (verb_id, tense, person)
);

create table if not exists public.catchphrase_cards (
  id uuid primary key default gen_random_uuid(),
  prompt_text text not null,
  answer_tokens text[] not null default '{}',
  taboo_tokens text[] not null default '{}',
  difficulty int not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.user_custom_words (
  id uuid primary key default gen_random_uuid(),
  device_id text not null,
  word text not null,
  gloss_en text not null,
  pos text not null default 'noun',
  tags text[] not null default '{}',
  difficulty int not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.srs_cards (
  id uuid primary key default gen_random_uuid(),
  device_id text not null,
  item_kind text not null,
  item_id uuid not null,
  ease double precision not null default 2.5,
  interval_days double precision not null default 0,
  due_at timestamptz not null default now(),
  reps int not null default 0,
  lapses int not null default 0,
  unique (device_id, item_kind, item_id)
);

create table if not exists public.session_scores (
  id uuid primary key default gen_random_uuid(),
  device_id text not null,
  mode text not null,
  score double precision not null default 0,
  detail jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists vocab_items_difficulty_idx on public.vocab_items (difficulty);
create index if not exists catchphrase_difficulty_idx on public.catchphrase_cards (difficulty);
create index if not exists user_custom_words_device_idx on public.user_custom_words (device_id);
create index if not exists srs_cards_due_idx on public.srs_cards (device_id, due_at);

alter table public.vocab_items enable row level security;
alter table public.verbs enable row level security;
alter table public.verb_conjugations enable row level security;
alter table public.catchphrase_cards enable row level security;
alter table public.user_custom_words enable row level security;
alter table public.srs_cards enable row level security;
alter table public.session_scores enable row level security;

-- Prototype policies: anon can read content; anon can write progress tables.
-- Tighten when Auth is introduced.

drop policy if exists "anon read vocab" on public.vocab_items;
create policy "anon read vocab" on public.vocab_items for select to anon using (true);

drop policy if exists "anon read verbs" on public.verbs;
create policy "anon read verbs" on public.verbs for select to anon using (true);

drop policy if exists "anon read conjugations" on public.verb_conjugations;
create policy "anon read conjugations" on public.verb_conjugations for select to anon using (true);

drop policy if exists "anon read catchphrase" on public.catchphrase_cards;
create policy "anon read catchphrase" on public.catchphrase_cards for select to anon using (true);

drop policy if exists "anon rw custom words" on public.user_custom_words;
create policy "anon rw custom words" on public.user_custom_words
  for all to anon using (true) with check (true);

drop policy if exists "anon rw srs" on public.srs_cards;
create policy "anon rw srs" on public.srs_cards
  for all to anon using (true) with check (true);

drop policy if exists "anon insert scores" on public.session_scores;
create policy "anon insert scores" on public.session_scores
  for insert to anon with check (true);

drop policy if exists "anon read scores" on public.session_scores;
create policy "anon read scores" on public.session_scores
  for select to anon using (true);
