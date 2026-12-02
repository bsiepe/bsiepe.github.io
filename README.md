# bsiepe.github.io

Source of my academic website, [bsiepe.github.io](https://bsiepe.github.io), and my CV.

- `data/*.yml`: publications, talks, workshops, software, CV sections, news, profile.
  Checked against `schema/` by `npm run validate`.
- `content/`: blog posts and legal pages (Markdown).
- `site/`: the website (Astro). `cv/`: the CV (Typst).
- `talks/`, `workshops/`, `files/images/`: slides and photos, served at the same paths.

Every push to `main` validates the data, builds the CV and the site, and deploys to
GitHub Pages (`.github/workflows/site.yml`).

## Local preview

On Windows, open PowerShell in the repo root and paste one block at a time.
Every block runs from the repo root.
`fnm exec --using=24` runs a command with Node 24 (the default Node is too old),
and fnm needs `npm.cmd` instead of `npm`.

**Preview the website.** Wait for `http://localhost:4321/`, open it in the browser.
`Ctrl+C` stops it.

```powershell
fnm exec --using=24 npm.cmd --prefix site run dev
```

**After changing `data/`:** check the data, rebuild the CV (PDFs in `build\cv\`, the
full one is `full.pdf`) and the exports. Then stop the preview (`Ctrl+C`) and start it again: it does
not reliably pick up changes to `data/` or a new CV on its own.

```powershell
fnm exec --using=24 npm.cmd run validate
fnm exec --using=24 npm.cmd run cv
fnm exec --using=24 npm.cmd run export
```

**Once, and after dependency updates:** install the packages.

```powershell
fnm exec --using=24 npm.cmd install
fnm exec --using=24 npm.cmd --prefix site install
```

**Production build with search** (what GitHub deploys). `Ctrl+C` stops it.

```powershell
fnm exec --using=24 npm.cmd --prefix site run build
fnm exec --using=24 npm.cmd --prefix site run preview
```

On macOS or Linux, with Node 24 and Typst installed, the same commands work
with plain `npm` in place of `fnm exec --using=24 npm.cmd`.
