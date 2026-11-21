# Architecture & Implementation Plan: Folio Admin Web Portal

A dedicated, lightweight web application for administrators to manage the **Folio** books catalog, handle EPUB file and cover art uploads, and maintain content consumed by the Flutter mobile app.

---

## 1. System Architecture & Boundaries

```mermaid
flowchart TD
    subgraph Admin Web [Admin Web Portal]
        A1[Google OAuth Login] --> A2{Admin Whitelist Check}
        A2 -- Unauthorized --> A3[Sign Out & Access Denied]
        A2 -- Authorized --> A4[Admin Dashboard & CRUD Engine]
        A4 --> A5[Book Catalog Manager]
        A4 --> A6[Storage Asset Manager]
    end

    subgraph Supabase Backend [Shared Supabase Project: Books-Apps]
        Auth[Supabase Auth - Google Provider]
        DB[(PostgreSQL)]
        DB_Books[public.books]
        DB_Profiles[public.profiles: is_admin = true]
        Storage[Supabase Storage Buckets]
        Bucket_Covers[bucket: book-covers]
        Bucket_Epubs[bucket: books-epub]
    end

    subgraph Consumer App [Folio Flutter Mobile App]
        Reader[Readers / Users]
    end

    A1 <-->|OAuth Flow| Auth
    A4 -->|INSERT / UPDATE / DELETE| DB_Books
    A4 -->|Upload Covers & EPUBs| Storage
    DB_Profiles -->|Security Definer RLS| DB_Books
    DB_Profiles -->|Security Definer RLS| Storage
    Reader -->|SELECT Only| DB_Books
    Reader -->|GET Assets| Storage
```

---

## 2. Admin Authentication & Role-Based Access Control (RBAC)

### A. Shared Auth with Strict Role Gating
- Uses the same Supabase project (`kfjyqnqpqcxxmjfgircu`) and existing Google OAuth provider.
- Admin authentication is restricted by an `is_admin` boolean flag in `public.profiles` or an explicit admin whitelist table.

### B. Database Migration Required
```sql
-- 1. Add is_admin column to profiles
alter table public.profiles
add column if not exists is_admin boolean default false;

-- 2. Mark primary administrator
update public.profiles
set is_admin = true
where email = 'raflyrajwa150105@gmail.com';

-- 3. Restrict books DDL/DML to Admins only
create policy "Only admins can insert books"
  on public.books for insert
  to authenticated
  with check (
    exists (
      select 1 from public.profiles
      where id = auth.uid() and is_admin = true
    )
  );

create policy "Only admins can update books"
  on public.books for update
  to authenticated
  using (
    exists (
      select 1 from public.profiles
      where id = auth.uid() and is_admin = true
    )
  );

create policy "Only admins can delete books"
  on public.books for delete
  to authenticated
  using (
    exists (
      select 1 from public.profiles
      where id = auth.uid() and is_admin = true
    )
  );
```

### C. Storage Buckets & Policies
1. **`book-covers`** (Public bucket):
   - `SELECT`: Allowed for all (`anon`, `authenticated`).
   - `INSERT / UPDATE / DELETE`: Restricted to `is_admin = true`.
2. **`books-epub`** (Public or Authenticated bucket):
   - `SELECT`: Allowed for authenticated readers.
   - `INSERT / UPDATE / DELETE`: Restricted to `is_admin = true`.

---

## 3. Tech Stack Recommendation for Admin Web

| Layer | Choice | Rationale |
| :--- | :--- | :--- |
| **Framework** | **Next.js 14+ (App Router)** or **Vite + React** | Fast file upload handling, clean responsive dashboard UI, native web file drag-and-drop. |
| **UI Library** | **Tailwind CSS + Shadcn UI** | Matches the minimal Notion aesthetic; lightweight, modular data tables and modals. |
| **Backend Client** | `@supabase/supabase-js` | Official SDK with built-in auth state listeners and resumable file uploads (Tus). |
| **EPUB Processing** | `epubjs` / `jszip` (Browser side) | Auto-extracts metadata (title, author, cover, sample passages) upon dragging an `.epub` file. |

---

## 4. Feature Specifications

### 1. Admin Authentication Flow
- Single sign-in button: **"Continue with Google (Admin)"**.
- On auth callback:
  ```ts
  const { data: profile } = await supabase
    .from('profiles')
    .select('is_admin')
    .eq('id', user.id)
    .single();

  if (!profile?.is_admin) {
    await supabase.auth.signOut();
    throw new Error('Access Denied: Account lacks administrative privileges.');
  }
  ```

### 2. Catalog Management (CRUD)
- **Book List (Read)**:
  - Data table with cover preview, title, author, genres, rating, and total pages.
  - Quick search and genre filter.
- **Upload Book (Create)**:
  - EPUB & Cover drag-and-drop zone.
  - Automatic extraction of title, author, and cover thumbnail if provided via EPUB.
  - Passages input field (multiline / array) for Spotify-style lyrics synchronization.
- **Edit Book (Update)**:
  - Update title, author, description, rating, and genres.
  - Replace cover image (automatically replaces file in `book-covers`).
  - Replace or re-upload EPUB file (automatically replaces file in `books-epub`).
- **Remove Book (Delete)**:
  - Confirmation prompt before deletion.
  - Automatic cleanup of associated storage objects in `book-covers` and `books-epub`.

---

## 5. Implementation Roadmap

1. **Step 1: Database RBAC & Storage Setup**
   - Run SQL migration to add `is_admin` to `public.profiles`.
   - Create buckets `book-covers` and `books-epub` with admin-only upload policies.
   - Promote admin account (`raflyrajwa150105@gmail.com`).

2. **Step 2: Admin Web Project Initialization**
   - Scaffold web application (Next.js or React + Tailwind).
   - Configure Supabase client with project URL and Anon key.

3. **Step 3: Auth & Protected Route Guard**
   - Google OAuth sign-in flow.
   - Client & server auth middleware checking `is_admin`.

4. **Step 4: Book CRUD & Asset Upload Pipelines**
   - Implement storage upload service for images and `.epub` files.
   - Build responsive form for book metadata + lyrics passage arrays.
   - Build book listing table and delete confirmation modal.

5. **Step 5: End-to-End Verification**
   - Upload sample book and cover from Admin Web.
   - Verify immediate live appearance in the Folio Flutter Reader mobile app.
