# Scan & Vind

Mobile-first PWA built with **Vite + React + TypeScript + Tailwind CSS + Supabase**.

> Current status: **Phase 2 — design baseline.**
> Brand colors, typography, mobile shell (top header + bottom nav) and core UI
> primitives are in place. Auth, real data, and feature screens are added in
> the following phases.

## Requirements

- Node.js 18+ (recommended: latest LTS)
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

| Script         | Purpose                                  |
| -------------- | ---------------------------------------- |
| `npm run dev`  | Start Vite dev server with HMR           |
| `npm run build`| TypeScript check + production build      |
| `npm run preview` | Preview the production build         |
| `npm run typecheck` | Run TypeScript without emitting    |

## Project layout

```
public/                     PWA assets (logo, background)
src/
  App.tsx                   Route configuration (React Router)
  main.tsx                  React entry point
  components/
    AppShell.tsx            Mobile shell with header + bottom nav
    TopHeader.tsx           Sticky top header (back, title, account)
    BottomNav.tsx           5-tab bottom navigation
    ui/                     Card, Pill, Progress, Sheet, EmptyState, IconBadge
  lib/
    cn.ts                   classnames helper
    format.ts               Display helpers (usage text, dates, etc.)
    supabase.ts             Typed Supabase client
  pages/
    WelcomePage.tsx         Phase 2 landing
    DesignPreviewPage.tsx   Visual UI primitive catalog (/design)
    NotFoundPage.tsx        404 fallback
  styles/globals.css        Tailwind layers + utility classes
  types/database.ts         Typed shape of the Supabase schema
  vite-env.d.ts             Vite + PWA + env typings
index.html                  Vite entry HTML (Inter font + PWA meta)
tailwind.config.js          Scan & Vind brand tokens
vite.config.ts              Vite + React + PWA configuration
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

## Phase plan

| Phase | Status | Scope |
| ----- | ------ | ----- |
| 0 — Inventory                  | ✅ done | Mapped state of repo & Supabase schema |
| 1 — Remove Flutter             | ✅ done | Deleted `lib/`, `ios/`, `android/`, `pubspec*`, etc. |
| 2 — Vite + React + Tailwind + PWA scaffold | ✅ done | Branded shell, design preview, runnable dev server |
| 3 — Supabase client + env      | next    | `.env.local`, typed client, basic queries |
| 4 — Auth                       | next    | Login / register / reset, `AuthProvider`, protected routes |
| 5 — Data layer                 | next    | Locations / containers / items / tags / documents hooks |
| 6 — App navigation             | next    | Full route map, protected segments |
| 7 — Feature screens            | next    | Dashboard, Locations, Containers, Items, Search, QR, QuickStash, Documents, Account, Settings, Admin |
| 8 — Quality & release          | next    | Typecheck, lint, PWA polish, deploy notes |
