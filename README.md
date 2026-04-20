# HKEYETNA

HKEYETNA is a production-minded Flutter + Supabase travel app for discovering Tunisia through themed trips, regional exploration, local artisans, accommodations, restaurants, activities, and impact-aware bookings.

This project is fully in English and includes:

- mobile-first Flutter app structure
- Riverpod state management
- GoRouter navigation
- Supabase-ready architecture
- local demo mode when Supabase is not configured
- onboarding and interest capture right after first sign-up
- trip planner and rules-based recommendation engine
- favorites, bookings, payments, and profile flows
- SQL schema and starter seed data for all 24 Tunisian governorates

## Project structure

```text
lib/
  config/
  core/
  features/
  shared/
  theme/
supabase/
  migrations/
  seed.sql
assets/
  data/
  images/
tooling/
```

## Setup

1. Install Flutter stable and verify it with `flutter doctor`.
2. Create a Supabase project.
3. Copy `.env.example` to `.env`.
4. Fill in:

```env
SUPABASE_URL=https://your-project-ref.supabase.co
SUPABASE_ANON_KEY=your-public-anon-key
```

5. Install dependencies:

```bash
flutter pub get
```

6. Run the SQL migration in your Supabase SQL editor:

```text
supabase/migrations/0001_initial_schema.sql
```

7. Seed the starter Tunisia dataset:

```text
supabase/seed.sql
```

8. Add your own images when ready:

- `assets/images/regions/`
- `assets/images/places/`
- `assets/images/banners/`
- `assets/images/onboarding/`
- `assets/images/mockups/`

The app uses safe placeholder widgets when an expected image is missing.

9. Launch locally:

```bash
flutter run
```

## Supabase notes

The app works in two modes:

- Demo mode: if `.env` is empty, the app still runs using bundled local JSON data and local persistence.
- Connected mode: if Supabase keys are provided, the app initializes Supabase Auth and sync-ready repositories.

## Visitor profile capture

Immediately after first sign-up, the app asks the visitor to choose:

- travel interests
- travel style
- preferred governorates

That profile is stored locally and is also ready to sync into the `profiles` table in Supabase.

## Regenerating demo data

The repository includes a generator script for Tunisia starter content:

```bash
python tooling/generate_demo_data.py
```

It outputs:

- `supabase/seed.sql`
- `assets/data/governorates.json`
- `assets/data/places.json`
- `assets/data/artisans.json`
- `assets/data/activities.json`
- `assets/data/banners.json`

## Customizing content

- replace placeholder copy with your final brand voice
- swap local demo assets with your production images
- extend categories, partners, and booking logic
- connect a real payment provider behind the existing payment abstraction layer
