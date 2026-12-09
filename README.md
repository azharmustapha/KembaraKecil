# KembaraKecil

Phone-first web app for parents in Kuala Lumpur and Selangor to find family outings by child age stage (Bayi, Toddler, Prasekolah, Kanak-kanak) and sort them by distance from home, current location, or a chosen area.

Requirements and decisions: [docs/KembaraKecil_BRS.md](docs/KembaraKecil_BRS.md). Backlog: [todo.md](todo.md). Contributor guide: [AGENTS.md](AGENTS.md).

## Prerequisites

- Node.js 22.18 or later (the tests run TypeScript directly with Node's built-in test runner)
- npm 10 or later

## Commands

```bash
npm install        # install exact versions from package-lock.json
npm run dev        # development server at http://localhost:3000
npm test           # domain tests (age stages, filters, distance, money, storage, catalog)
npm run typecheck  # generate Next.js route types, then strict TypeScript check
npm run lint       # ESLint
npm run build      # production build
npm start          # serve the production build
```

## Where things are

- `src/app/` pages: home (`/`), discovery (`/destinasi`), details (`/destinasi/[slug]`), not found
- `src/components/` age-stage picker, discovery filters and location, destination card
- `src/lib/` pure logic: `age.ts`, `filter.ts`, `geo.ts`, `money.ts`, `storage.ts`, `catalog-validate.ts`
- `src/data/catalog.json` destination records, copied from `docs/catalog/starter_catalog.json`
- `tests/` domain tests

## Catalog

Every record is a draft until a curator checks it (BRS OP01). The app shows a preview notice while drafts are listed. Prices are integer sen; `null` means unknown and `0` means verified free. The build fails if a record has a bad slug, duplicate id, non-integer price, or bad source date.

After editing `docs/catalog/starter_catalog.json`, copy it to `src/data/catalog.json` and run `npm test`.

## Privacy

The starting location is rounded to about 1 km and kept only in the browser's localStorage under `kembara-kecil:v1`. It is never sent to a server.
# KembaraKecil
