# luckygrindit.github.io
LUCKY GRIND IT apps: company site, TolongLah intro page, privacy policies and support pages.

Built with [Astro](https://astro.build). Node 24.

```
npm install
npm run build        # builds into dist/
npm run check:urls   # legacy pages must be in dist/ byte for byte unchanged
npm run preview      # http://localhost:4321
```

- `src/pages/index.astro`: company homepage (English).
- `src/pages/tolonglah/[...lang].astro`: TolongLah page at `/tolonglah/` (en), `/tolonglah/ms/`, `/tolonglah/zh/` (`/tolonglah/en/` redirects to `/tolonglah/`).
- `src/i18n/*.json`: all page text.
- `src/assets/screens/app/`: real TolongLah App screens per language, made by `tools/app-screens/capture.ps1` (renders the App's widgets with fake data from a `git archive` export; the App repo is not changed).
- `public/`: files copied as is. The legal pages (`tolonglah/privacy`, `terms`, `delete-account`) and `savetoday/` live here and must not be edited by the site build. `scripts/legacy-files.json` holds their hashes.
- Deploy: `.github/workflows/deploy.yml` (needs Settings → Pages → Source = GitHub Actions).
