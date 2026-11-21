-- =============================================================================
-- USER APP DATABASE SCHEMA (Consumer Read-Only Books & Private User Telemetry)
-- =============================================================================

-- 1. Books Catalog (Populated by Admin Web App, Read-Only for Readers)
create table if not exists public.books (
  id uuid default gen_random_uuid() primary key,
  title text not null,
  author text not null,
  description text,
  cover_url text,
  epub_url text,
  total_pages int default 250,
  total_chapters int default 1,
  estimated_read_time_min int default 60,
  rating float default 4.8,
  genres text[] default '{}',
  passages text[] default '{}',
  created_at timestamptz default now()
);

alter table public.books enable row level security;

-- Readers can view all books
create policy "Books are viewable by everyone"
  on public.books for select
  to authenticated, anon
  using ( true );


-- 2. User Reading Progress & Personal Shelf
create table if not exists public.user_books (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references public.profiles(id) on delete cascade not null,
  book_id uuid references public.books(id) on delete cascade not null,
  status text check (status in ('want_to_read', 'reading', 'finished')) default 'reading',
  current_cfi text,
  current_chapter text default 'Chapter 1',
  current_page int default 1,
  progress_percent float default 0.0,
  last_read_at timestamptz default now(),
  unique(user_id, book_id)
);

alter table public.user_books enable row level security;

create policy "Users can view their own reading progress"
  on public.user_books for select
  to authenticated
  using ( (select auth.uid()) = user_id );

create policy "Users can insert their own reading progress"
  on public.user_books for insert
  to authenticated
  with check ( (select auth.uid()) = user_id );

create policy "Users can update their own reading progress"
  on public.user_books for update
  to authenticated
  using ( (select auth.uid()) = user_id );

create policy "Users can delete their own reading progress"
  on public.user_books for delete
  to authenticated
  using ( (select auth.uid()) = user_id );


-- 3. Highlights & Marginalia Notes
create table if not exists public.highlights (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references public.profiles(id) on delete cascade not null,
  book_id uuid references public.books(id) on delete cascade not null,
  book_title text,
  author text,
  cfi_range text,
  selected_text text not null,
  note text,
  color_hex text default '#E2C799',
  page_number int default 1,
  created_at timestamptz default now()
);

alter table public.highlights enable row level security;

create policy "Users can view their own highlights"
  on public.highlights for select
  to authenticated
  using ( (select auth.uid()) = user_id );

create policy "Users can insert their own highlights"
  on public.highlights for insert
  to authenticated
  with check ( (select auth.uid()) = user_id );

create policy "Users can delete their own highlights"
  on public.highlights for delete
  to authenticated
  using ( (select auth.uid()) = user_id );

