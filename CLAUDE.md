# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Website for the Fawzy Elkababgy restaurant: a bilingual (Arabic default/RTL, English/LTR) public menu site plus an English-only `/admin` dashboard. Angular 21 standalone SPA (project name in `angular.json` is still `restro-menu`), Bootstrap 5, Supabase backend, deployed as static files on Vercel (with a GitHub Pages mirror).

## Commands

Node >= 22, npm.

```bash
npm start                      # ng serve on http://localhost:4200
npm run build                  # production build → dist/restro-menu/browser
npm run build:pages            # build with --base-href=/fawzy_elkabagy/ (GitHub Pages)
npm test                       # Vitest via @angular/build:unit-test
npx ng test --include src/app/public-menu/home/home.spec.ts   # single spec file
npm run export:data            # Supabase → public/data (needs .env service role key); --dry-run / --skip-assets
npm run upload:menu-images     # push local menu images to Supabase Storage
npm run upload:category-images
```

No lint script is configured; formatting is Prettier (`.prettierrc`: printWidth 100, single quotes, Angular parser for HTML).

## Architecture

### Two data paths (the key thing to understand)

- **Public site never reads Supabase.** `MenuService` (`src/app/core/services/menu.service.ts`) fetches `/data/site-data.json` once and serves categories, products, signatures, locations, reach-out info and menu PDF from it. This is deliberate: Supabase free tier egress limits and Vercel bandwidth. Do not add per-visit Supabase reads to public pages.
- **Admin reads/writes Supabase directly** via `SupabaseService` / `AdminService` / `AuthService` with the anon key in `src/environments/environment.ts`; RLS grants authenticated users full access. Admin routes are guarded by `core/guards/auth.guard.ts`. The one public write is the contact form (`AdminService.submitContactMessage` → `contact_messages`, anon insert allowed by RLS).

### Publish flow

Admin edits do not appear on the public site until **Publish**:

1. Admin dashboard (`src/app/admin/dashboard/dashboard.ts`) POSTs to `/api/publish` with the user's Supabase JWT.
2. Vercel serverless function `api/publish.js` (helpers in `api/_lib.js`) verifies the admin and dispatches the GitHub workflow `.github/workflows/publish-data.yml`. `api/publish-status.js` polls the run.
3. The workflow runs `npm run export:data` (`scripts/export-static-data.mjs`), which writes `public/data/site-data.json`, downloads images to `public/data/images/` and the PDF to `public/data/menu.pdf`, then commits to `master`.
4. The push triggers a Vercel redeploy (and `deploy-github-pages.yml`).

`public/data/` is generated output — regenerate via export rather than hand-editing. `vercel.json` rewrites everything except `/api/*` to `index.html`.

### Frontend layout

- `src/app/public-menu/` — public pages (`home` holds the embedded menu and signature carousel; `/menu` is a pdf.js viewer of the menu PDF). Shared public styles live in `public-menu.css`, admin styles in `admin/admin.css`; both are global styles registered in `angular.json`, not component styles.
- `src/app/admin/` — lazy-loaded CRUD pages under `AdminShell`.
- `src/app/core/` — services, models, guards, i18n.
- All routes are lazy `loadComponent`; components use signals.

### i18n

Custom, not `@angular/localize`. Translation dictionaries in `core/i18n/{arabic,english}/` merged in `translations.ts`; use the `translate` pipe or `TranslationService.t(key, params)`. `LanguageService` persists the language in localStorage (`menu-language`) and `DirectionService` sets `dir` on the document. Bilingual DB content uses `_en`/`_ar` column pairs (e.g. `hours_en`, `hours_ar`). Admin UI is English only.

### Supabase

- Active project ref `hviscqhamtdmjorhuoum` (org fawzy-live). Older refs listed in `docs/supabase.md` are retired — do not use them.
- `supabase/` mirrors the remote DB. **Sync rule:** any remote schema/data change must add a file in `supabase/migrations/`, refresh `supabase/schema.sql`, and update `docs/supabase*.md`.
- Categories/products are soft-deleted (`is_deleted = true`, also deactivated). Signature carousel = `products.is_signature` ordered by `signature_sort_order`.
- Storage buckets: `product-images`, `menu-pdfs`.
- `.github/workflows/supabase-keepalive.yml` pings daily so the free project doesn't pause.
- Server-only secrets (`SUPABASE_SERVICE_ROLE_KEY`, `GITHUB_TOKEN`) belong in `.env` / Vercel / GitHub secrets — see `.env.example`.

### Performance constraints

Bandwidth on Vercel Hobby is a real limit (see `.cursor/plans/vercel_bandwidth_audit_*.plan.md`): keep below-fold images `loading="lazy"`, don't prefetch the large menu PDF on app boot, and keep image filenames stable when recompressing so `site-data.json` doesn't change. Production budget: initial bundle warning at 600 kB, error at 2 MB.

## Docs

`docs/` has the detailed references: `admin.md` (admin routes, storage), `public-menu-data.md` (UI → table mapping), `supabase-schema.md` (tables, RLS), `static-publish-setup.md` (secrets and publish setup), `domain.md`.
