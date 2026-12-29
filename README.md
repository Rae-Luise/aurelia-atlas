# ✦ Aurelia Atlas · 星旅世界志

Interactive 3D Globe + 2D Real-Province Travel Check-in Atlas (`中文 / English / Deutsch`).

## Features
- **3D Star Globe**: Rotate the Earth, illuminate visited realms (EU unified + individual countries worldwide, with Taiwan/HK/Macau unified under China), and click to unfold real 2D provinces.
- **2D Real-Province Atlas**: Midnight Gilded Star Chart (default) & Vintage Parchment Day theme, flashlight mist reveal, 3D province lift on hover, drag-to-connect city routes with transport modes & transit duration, and real-city verification.
- **Accounts & Friends**: Language preference on sign-up, customizable traveler nickname & Star Passport, 3-step animated onboarding tour, privacy controls, and friend planet visits.

## China-Accessible Free Hosting (Recommended)
1. **Tencent Cloud EdgeOne Pages** (free tier, fast in mainland China):
   - Connect this GitHub repository in EdgeOne Pages (`Framework: None / Static`, `Output Directory: .`).
   - Every push to `main` auto-deploys with a free HTTPS URL.
2. **Cloud Database & Login (MemFire Cloud / Supabase)**:
   - Run [`supabase_schema.sql`](./supabase_schema.sql) in the SQL Editor of your MemFire Cloud (domestic) or Supabase project.
   - Fill `SUPABASE_URL` and `SUPABASE_ANON_KEY` in `index.html`.
