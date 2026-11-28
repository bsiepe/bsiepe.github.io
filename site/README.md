# Website

Astro site, based on the [astro-scholar](https://github.com/shravanngoswamii/astro-scholar)
theme (MIT, see `LICENSE`; the theme's own README is `README.theme.md`).

The site has no content of its own. It reads:

- `../data/*.yml` through `src/lib/data.ts` (validated by `../scripts/validate.mjs`),
- `../content/blog/<slug>/index.md` as the `blog` collection,
- files outside `site/` (talk slides, photos, the CV PDF), copied into `public/`
  under their original paths by `scripts/sync-assets.mjs` before every dev and build run.

## Commands

See "Local preview" in `../README.md`: copy-paste commands, all run from the repo root.
`build` also writes the search index and checks the URL mapping.
CI runs the same steps (`../.github/workflows/site.yml`).
