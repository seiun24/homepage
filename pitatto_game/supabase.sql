-- Supabase SQL Editor에서 실행
-- 전제: Authentication > Providers > Anonymous Sign-Ins 활성화

-- 모든 플레이 기록
create table if not exists public.records (
  id          bigint generated always as identity primary key,
  user_id     uuid not null default auth.uid() references auth.users(id) on delete cascade,
  song_id     text not null,
  difficulty  text not null check (difficulty in ('EASY','NORMAL','HARD','EXPERT')),
  score       integer not null,
  max_combo   integer not null,
  accuracy    numeric(5,2) not null,
  rank        text not null,
  perfect     integer, great integer, bad integer, miss integer,
  speed       numeric(3,1),
  offset_ms   integer,
  failed      boolean not null default false,
  played_at   timestamptz not null default now()
);
create index if not exists records_lookup on public.records (user_id, song_id, difficulty, played_at desc);

-- 곡/난이도별 최고기록 (사용자당 1행)
create table if not exists public.best_records (
  user_id     uuid not null default auth.uid() references auth.users(id) on delete cascade,
  song_id     text not null,
  difficulty  text not null check (difficulty in ('EASY','NORMAL','HARD','EXPERT')),
  score       integer not null,
  max_combo   integer not null,
  accuracy    numeric(5,2) not null,
  rank        text not null,
  achieved_at timestamptz not null default now(),
  primary key (user_id, song_id, difficulty)
);

-- RLS: 본인 데이터만 읽기/쓰기
alter table public.records      enable row level security;
alter table public.best_records enable row level security;

create policy "records_select_own" on public.records for select using (auth.uid() = user_id);
create policy "records_insert_own" on public.records for insert with check (auth.uid() = user_id);

create policy "best_select_own" on public.best_records for select using (auth.uid() = user_id);
create policy "best_insert_own" on public.best_records for insert with check (auth.uid() = user_id);
create policy "best_update_own" on public.best_records for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
