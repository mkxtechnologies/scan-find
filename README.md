# Scan & Vind

Mobile-first PWA built with **Vite + React + TypeScript + Tailwind CSS + Supabase**.

> Current status: **Phase 7 — quality & release baseline.**  
> Auth, services, CRUD screens, search, admin (super-admin e-mail), documents list
> (upload UI intentionally deferred), ESLint + Prettier, and GitHub Actions CI are in
> place.

## Requirements

- Node.js 18+ (recommended: **20 LTS**, matches CI)
- A Supabase project (URL + anon key)

## Quick start

```bash
# 1. Install dependencies
npm install

# 2. Configure Supabase
cp .env.example .env.local
# Edit .env.local and paste your project's VITE_SUPABASE_URL + VITE_SUPABASE_ANON_KEY

# 3. Start the dev server
npm run dev

# 4. Production build
npm run build && npm run preview
```

The dev server runs on http://localhost:5173 by default.

## Scripts

| Script                 | Purpose                                     |
| ---------------------- | ------------------------------------------- |
| `npm run dev`          | Start Vite dev server with HMR              |
| `npm run build`        | TypeScript check + production build (+ PWA) |
| `npm run preview`      | Preview the production build                |
| `npm run typecheck`    | Run TypeScript without emitting             |
| `npm run lint`         | ESLint (flat config)                        |
| `npm run lint:fix`     | ESLint with `--fix`                         |
| `npm run format`       | Prettier write                              |
| `npm run format:check` | Prettier check (used in CI)                 |

Local “full check” (same steps as CI, minus checkout):

```bash
npm run typecheck && npm run lint && npm run format:check && npm run build
```

**Note:** `npm run build` can fail in some restricted environments when Workbox/Terser
runs service-worker generation; run it on a normal machine or in CI if you see an
`Unexpected early exit` error from the PWA plugin.

## CI

GitHub Actions (`.github/workflows/ci.yml`) runs on pushes and pull requests to
`main` / `master`: `npm ci`, then `typecheck`, `lint`, `format:check`, and `build`.

## Project layout

```
public/                     PWA assets (logo, background)
src/
  App.tsx                   Route configuration (React Router)
  main.tsx                  React entry point
  components/               App shell, nav, guards, UI primitives
  contexts/                 AuthProvider
  lib/                      supabase, helpers, nav paths
  pages/                    Feature screens + auth flows
  services/                 Supabase CRUD and queries
  styles/globals.css        Tailwind layers + utility classes
  types/database.ts         Row/shape types for Supabase tables
index.html                  Vite entry HTML (Inter font + PWA meta)
tailwind.config.js          Scan & Vind brand tokens
vite.config.ts              Vite + React + PWA configuration
eslint.config.js            ESLint flat config
```

## Design tokens

Tailwind exposes the brand palette under the `brand`, `surface` and `ink`
namespaces, ported 1:1 from the previous Flutter `theme.dart`:

- `brand.primary` `#003073` · `brand.primaryContainer` `#1C4792`
- `brand.secondary` `#C68B32` · `brand.secondaryContainer` `#F3D7AA`
- `surface` `#F7F9FC` · `surface-lowest` `#FFFFFF` · `surface-low` `#F2F4F7`
- `ink` `#191C1E` · `ink-muted` `#434751`

Open `/design` in the running app to see all primitives at once.

## Supabase

The Supabase client expects:

```
VITE_SUPABASE_URL
VITE_SUPABASE_ANON_KEY
```

Both come from your Supabase project Settings → API.

Without them the client falls back to a non-functional dummy URL and logs a
warning — the UI still renders, but auth and queries fail until you provide
valid credentials in `.env.local`.

### Auth redirect URLs (production)

Configure **Site URL** and **Redirect URLs** in Supabase Auth so they match your
deployed origin (HTTPS), for example:

- `https://<your-domain>/auth/callback` — e-mail confirmation / OAuth-style return
- `https://<your-domain>/reset-password` — password recovery link target

The app uses `window.location.origin` when calling `signUp` and
`resetPasswordForEmail`, so the deployed hostname must be allowlisted.

## Deploy (static hosting)

1. Set **environment variables** on the host (e.g. Netlify, Vercel, Cloudflare
   Pages): `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY` (build-time for Vite).
2. Build command: `npm ci && npm run build`; publish directory: **`dist`**.
3. Ensure **HTTPS** — required for service workers / PWA installability in most
   browsers.
4. After first deploy, add the real **redirect URLs** in Supabase and test login,
   register, reset password, and deep links (e.g. `/locations/:id`).

### PWA checklist

- Icons / manifest are wired in `vite.config.ts` (`vite-plugin-pwa`).
- Confirm `start_url` and `scope` match how the app is hosted (root vs subpath).
- **Storage:** document uploads are not exposed in the UI yet; when you add them,
  create a private bucket + RLS policies and document the bucket name in your ops
  notes.

## Phase plan

| Phase                                      | Status  | Scope                                                                                     |
| ------------------------------------------ | ------- | ----------------------------------------------------------------------------------------- |
| 0 — Inventory                              | ✅ done | Mapped repo & Supabase schema                                                             |
| 1 — Remove Flutter                         | ✅ done | Web-only stack; Flutter assets removed                                                    |
| 2 — Vite + React + Tailwind + PWA scaffold | ✅ done | Branded shell, design preview, dev server                                                 |
| 3 — Supabase client + env                  | ✅ done | `.env.example`, client, env typings                                                       |
| 4 — Auth + routes                          | ✅ done | Login / register / reset / callback, `AuthProvider`, protected routes                     |
| 5 — Data layer + screens                   | ✅ done | Services, CRUD, Quick Stash, tags, documents list, admin, search                          |
| 6 — UI polish + documents                  | ✅ done | Layout parity, document upload deferred (info panel + `uploadDocument` stubbed for later) |
| 7 — Quality & release                      | ✅ done | ESLint, Prettier, CI workflow, deploy / PWA notes (this README)                           |
