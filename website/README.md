# Nitin Mahadev (`nithrium`) — Portfolio Website

Built with **Flutter Web** + **Supabase** and configured for **Vercel** deployment on `nithrium.publicvm.com`.

## Included
- **Portfolio Frontend** (`/`): Terminal-inspired dark UI featuring **WeedGuard AI**, **Hydro IQ**, GitHub Projects filter grid, **Education** timeline (VVCE, Mysuru), **Skills**, and live **Contact Form**.
- **Separate Admin Portal** (`/admin`): Protected by Supabase Auth to manage Projects, Education, Profile Settings, and Contact Messages.
- **Single SQL File**: `supabase_schema.sql` (tables, indexes, Row-Level Security policies, Storage bucket, and seed data).

## 1. Supabase Setup
1. Create a project at [supabase.com](https://supabase.com).
2. Open **SQL Editor** and run `supabase_schema.sql`.
3. In **Authentication → Users**, create your admin user (email + password) for `/admin`.
4. Copy your **Project URL** and **Anon Key** from **Project Settings → API**.

## 2. Build & Run Locally
```bash
flutter pub get
flutter run -d chrome --dart-define=SUPABASE_URL=YOUR_URL --dart-define=SUPABASE_ANON_KEY=YOUR_KEY
```

## 3. Deploy to Vercel (`nithrium.publicvm.com`)
1. Build the release web bundle:
   ```bash
   flutter build web --release --dart-define=SUPABASE_URL=YOUR_URL --dart-define=SUPABASE_ANON_KEY=YOUR_KEY
   ```
2. Deploy `website/build/web` to Vercel (or connect the `website/` root directory in Vercel). `vercel.json` handles `/admin` SPA routing automatically.
3. In Vercel **Project Settings → Domains**, add `nithrium.publicvm.com` and point your DNS record (`CNAME` or `A`) as shown by Vercel.
