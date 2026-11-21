# Implementation Plan: Folio (Soft Notion Book App)

A hybrid reading platform combining **Spotify's interaction model** (mini-player, content carousels, immersive lyrics-style reading experience) with **Notion's calm aesthetic** (warm minimalism, modular block layouts, tactile paper tones).

---

## 1. Tech Stack & Architecture

- **Framework**: Flutter 3.x (Dart 3.x)
- **State Management**: `flutter_riverpod`
- **Backend & Auth**: Supabase (`supabase_flutter`)
  - **Database**: PostgreSQL (profiles, books, reading telemetry, highlights)
  - **Storage**: Supabase Storage Buckets (`books-epub`, `book-covers`)
  - **Auth**: Email/Password + OAuth
- **EPUB Engine**: `epubx` / `epub_view` + local caching (`path_provider`, `dio`)
- **Typography & Theme**:
  - Headings & Reader: **Literata**
  - UI, Telemetry & Labels: **DM Sans**
  - Theme Tokens: Stitch Project `1329958875423748107` (*Warm Editorial Literary*)

---

## 2. Design System Tokens (Stitch "Soft Notion Book App")

### Color Palette
- **Canvas Base**: `#FCF9F8` (Cream Paper)
- **Surface Secondary**: `#F3EFEA` (Warm Stone)
- **Surface Elevated / Modal**: `#FFFFFF`
- **Primary Ink**: `#1E1E1E` (Charcoal Slate)
- **Secondary Ink**: `#57534E` (Muted Umber)
- **Primary Accent**: `#2E4B3E` (Bookish Deep Sage)
- **Secondary Accent**: `#D97746` (Warm Terracotta)
- **Dividers / Hairlines**: `#E6E1DA` (Neutral Linen)

### UI Components
- **Floating Mini-Reader**: Sticky bottom pill bar (12px above bottom navigation) displaying active cover, chapter, reading progress, and quick-resume.
- **Lyrics-Style Reading Mode**: Dimmed background text with active line/paragraph highlighted in high-contrast charcoal; auto-scroll toggle and speed controls ($1\times, 1.2\times, 1.5\times$).
- **Editorial Blocks**: Notion-like clean card rows with hairline separators.

---

## 3. Database Schema (Supabase)

```sql
-- Profiles
create table public.profiles (
  id uuid references auth.users on delete cascade primary key,
  display_name text,
  avatar_url text,
  daily_reading_goal_min int default 20,
  current_streak int default 0,
  created_at timestamptz default now()
);

-- Books Catalog
create table public.books (
  id uuid default gen_random_uuid() primary key,
  title text not null,
  author text not null,
  description text,
  cover_url text,
  epub_url text not null,
  total_chapters int default 1,
  estimated_read_time_min int,
  genres text[] default '{}',
  created_at timestamptz default now()
);

-- User Book Progress & Library
create table public.user_books (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references public.profiles(id) on delete cascade not null,
  book_id uuid references public.books(id) on delete cascade not null,
  status text check (status in ('want_to_read', 'reading', 'finished')) default 'reading',
  current_cfi text,
  current_chapter int default 0,
  progress_percent float default 0.0,
  last_read_at timestamptz default now(),
  unique(user_id, book_id)
);

-- Highlights & Notion-style Notes
create table public.highlights (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references public.profiles(id) on delete cascade not null,
  book_id uuid references public.books(id) on delete cascade not null,
  cfi_range text not null,
  selected_text text not null,
  note text,
  color_hex text default '#E2C799',
  created_at timestamptz default now()
);
```

---

## 4. Screen Mapping (Stitch Folio Screens)

| Screen Name | Stitch Screen ID | Key Responsibilities |
| :--- | :--- | :--- |
| **Log In** | `66d184b799c349aaae0da3b691615258` | Email/password login, social auth, password reset |
| **Sign Up** | `e17da783e29a4cfaaecc68419b3a7f9a` | Registration, initial reader preferences |
| **Folio - Home** | `79f0ee071df64a41b884e3e7a8c57dc7` | "Continue Reading" hero card, streaks, horizontal book trays, mini-player |
| **Search & Explore** | `299605795dfb42808ee278d62cb0ad85` | Genre pills, search index, curated collections |
| **Book Details** | `60f775b7c61e49289c4f9484e9f1c5fa` | Book cover, rating, synopsis, TOC preview, "Start Reading" CTA |
| **Reading Mode** | `2f9e95a34a924a29ad8687d3b3d38928` | Lyrics-style reading view, font size/theme switcher, auto-scroll |
| **Reader Profile** | `acf22eef4abe430380a52ccedb18f1a2` | Reading stats, saved quotes/notes list, theme customization |

---

## 5. Development Phases

- **Current Priority**: **UI / UX First (Flutter Offline & Mock Data)**. Supabase integration is deferred to Phase 2.

```mermaid
flowchart LR
    P1[Phase 1: Stitch UI/UX & Spotify Reading Flow] --> P2[Phase 2: Supabase Backend & EPUB Engine]
```

### Phase 1: UI/UX Implementation (Completed)
- [x] **Theme & Design Tokens**: [app_theme.dart](file:///c:/Users/rafly/Documents/GitHub/Books-Apss_Flutter/books_app_flutter/lib/theme/app_theme.dart) (*Warm Editorial Literary*: `#FCF9F8`, `#173428`, `#994619`, `#F3EFEA`).
- [x] **Core Models**: [book.dart](file:///c:/Users/rafly/Documents/GitHub/Books-Apss_Flutter/books_app_flutter/lib/models/book.dart) (`Book`, `SavedQuote`, `MockBooks`).
- [x] **Spotify-Style Mini-Reader Bar**: [mini_player_bar.dart](file:///c:/Users/rafly/Documents/GitHub/Books-Apss_Flutter/books_app_flutter/lib/widgets/mini_player_bar.dart).
- [x] **Main Navigation Shell**: [main_shell.dart](file:///c:/Users/rafly/Documents/GitHub/Books-Apss_Flutter/books_app_flutter/lib/screens/main_shell.dart).
- [x] **Home Dashboard**: [home_screen.dart](file:///c:/Users/rafly/Documents/GitHub/Books-Apss_Flutter/books_app_flutter/lib/screens/home_screen.dart) (Currently Reading Bento, Streak & Goal chips, Curated trays, Marginalia tile).
- [x] **Search & Explore**: [explore_screen.dart](file:///c:/Users/rafly/Documents/GitHub/Books-Apss_Flutter/books_app_flutter/lib/screens/explore_screen.dart) (Genre chips & book search).
- [x] **Book Details**: [book_detail_screen.dart](file:///c:/Users/rafly/Documents/GitHub/Books-Apss_Flutter/books_app_flutter/lib/screens/book_detail_screen.dart) (Floating cover with spine crease, metadata pills, TOC preview, Start Reading CTA).
- [x] **Spotify Lyrics-Style Reader**: [reader_screen.dart](file:///c:/Users/rafly/Documents/GitHub/Books-Apss_Flutter/books_app_flutter/lib/screens/reader_screen.dart) (Ambient dark green atmosphere, synchronized line spotlighting, auto-play pacing, bookmark/marginalia saving to local storage).
- [x] **Reader Profile & Marginalia**: [profile_screen.dart](file:///c:/Users/rafly/Documents/GitHub/Books-Apss_Flutter/books_app_flutter/lib/screens/profile_screen.dart) (Reading streak metrics, saved quotes manager).

### Phase 2: Supabase Account System & Auth (Completed)
- [x] **Supabase Service**: [supabase_service.dart](file:///c:/Users/rafly/Documents/GitHub/Books-Apss_Flutter/books_app_flutter/lib/services/supabase_service.dart) connected to project `Books-Apps` (`kfjyqnqpqcxxmjfgircu`).
- [x] **Log In Screen**: [login_screen.dart](file:///c:/Users/rafly/Documents/GitHub/Books-Apss_Flutter/books_app_flutter/lib/screens/auth/login_screen.dart) with Google OAuth and Email/Password options matching Stitch design.
- [x] **Sign Up Screen**: [signup_screen.dart](file:///c:/Users/rafly/Documents/GitHub/Books-Apss_Flutter/books_app_flutter/lib/screens/auth/signup_screen.dart) for registering reader name, email, and password.
- [x] **Android Deep Link Integration**: configured `io.supabase.folio://login-callback` in `AndroidManifest.xml` for Google OAuth redirection.
- [x] **Database Schema**: [20261105000000_auth_and_profiles.sql](file:///c:/Users/rafly/Documents/GitHub/Books-Apss_Flutter/supabase/migrations/20261105000000_auth_and_profiles.sql) with auto-profile creation trigger and RLS policies.
- [x] **Profile Screen Integration**: dynamic user data display and sign-out action in [profile_screen.dart](file:///c:/Users/rafly/Documents/GitHub/Books-Apss_Flutter/books_app_flutter/lib/screens/profile_screen.dart).

### Architecture Scope
- **Reader Mobile App (This Repository)**: Purely consumer-facing (reading books, lyrics-style playback, highlights/marginalia, personal library shelf, reading streaks). Read-only catalog access with private write access for user reading telemetry.
- **Admin Portal (Separate Web App)**: Dedicated portal for uploading EPUB files, configuring book metadata, and managing the public catalog. Detailed architecture and implementation plan documented in [admin_web_plan.md](file:///c:/Users/rafly/Documents/GitHub/Books-Apss_Flutter/documentation/admin_web_plan.md).

```mermaid
flowchart TD
    AdminWeb["Admin Web Portal (Uploads EPUBs & Catalog)"] -->|Writes| SupabaseBooks["Supabase: books table & storage"]
    SupabaseBooks -->|Read-Only| ReaderApp["Folio Reader App (Flutter)"]
    ReaderApp <-->|Read/Write Personal Telemetry| SupabaseUser["Supabase: user_books, highlights, profiles"]
```

### Phase 3: Repository Pattern & Database Architecture (Completed)
- [x] **Data Models**: [book.dart](file:///c:/Users/rafly/Documents/GitHub/Books-Apss_Flutter/books_app_flutter/lib/models/book.dart), [reading_progress.dart](file:///c:/Users/rafly/Documents/GitHub/Books-Apss_Flutter/books_app_flutter/lib/models/reading_progress.dart), [highlight.dart](file:///c:/Users/rafly/Documents/GitHub/Books-Apss_Flutter/books_app_flutter/lib/models/highlight.dart), [user_profile.dart](file:///c:/Users/rafly/Documents/GitHub/Books-Apss_Flutter/books_app_flutter/lib/models/user_profile.dart).
- [x] **Repository Layer**:
  - `BookRepository` ([MockBookRepository] & [SupabaseBookRepository])
  - `ReadingRepository` ([MockReadingRepository] & [SupabaseReadingRepository])
  - `HighlightRepository` ([MockHighlightRepository] & [SupabaseHighlightRepository])
  - `ProfileRepository` ([MockProfileRepository] & [SupabaseProfileRepository])
- [x] **Repository Locator**: [repository_locator.dart](file:///c:/Users/rafly/Documents/GitHub/Books-Apss_Flutter/books_app_flutter/lib/repositories/repository_locator.dart) with instant `useSupabase` toggle.
- [x] **Screen Decoupling**: All user views ([HomeScreen], [ExploreScreen], [BookDetailScreen], [ReaderScreen], [ProfileScreen], [MainShell]) now interact exclusively through abstract repository interfaces.
- [x] **Consumer SQL Migration**: [20261113000000_user_app_schema.sql](file:///c:/Users/rafly/Documents/GitHub/Books-Apss_Flutter/supabase/migrations/20261113000000_user_app_schema.sql) defining tables and RLS policies for books, user_books, and highlights.

