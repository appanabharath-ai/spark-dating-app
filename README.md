# Spark Dating App (starter)
Mobile-first dating app starter. This repository includes a React UI, Supabase integration, SQL schema and a preview mode.


## Requirements
- Node.js 20+ and npm
- Supabase project (free tier; verify current quotas before launch)

## Local development
1. Copy `.env.example` to `.env` and fill in your Supabase project URL and anon/public key.
2. In Supabase SQL Editor, run `supabase/schema.sql`.
3. In Supabase Authentication settings, configure email confirmation and your allowed redirect URLs.
4. Run `npm install`, then `npm run dev`.

## Deploy free on Cloudflare Pages
1. Upload this project to a GitHub repository.
2. Cloudflare Pages > Create a project > Connect to Git.
3. Framework preset: Vite; build command `npm run build`; output directory `dist`.
4. Add environment variables `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` in Pages settings.
5. Redeploy, then add your Pages URL to Supabase Auth redirect URLs.

## Current scope and caveats
- Without Supabase environment variables, app is in preview mode using sample profiles; demo likes and chat are local and not persisted.
- With credentials, login, profiles, discovery, likes/matches and messages connect to Supabase.
- Match trigger creates a match after mutual likes.
- UI still needs production-grade image upload/storage, realtime unread indicators, incoming-like privacy design, age verification, admin moderation tools, consent/privacy policy, abuse review workflows, location privacy and extensive security testing before public launch.
- Never put the Supabase service-role key in browser/client environment variables. Use only the anon/public key.
- Keep the product 18+; don't allow minors to register.
