# Grafana for Tizen 7 (Chromium 94)

Builds of the official Grafana frontend that run in the browser of Samsung Tizen 7 signage displays (tested on a QM43C, which runs Chromium 94). Only the frontend is rebuilt. The server is the official one.

This repo is a build recipe, not a fork. GitHub Actions takes an upstream Grafana release, applies the changes in `tizen7/`, builds the frontend and publishes:

- a GitHub release `v<version>-tizen7`, with the `public/build` tarball and the source diff
- a container image `ghcr.io/stefannyffenegger/grafana-tizen7:<version>`, plus `:<major.minor>` (for example `:12.4`), which follows the newest build of that line

## Use it

    docker pull ghcr.io/stefannyffenegger/grafana-tizen7:12.4

Run it in place of `grafana/grafana`, with the same volumes and environment variables.

For a non-Docker install, download the tarball from the release and replace `<grafana home>/public/build` with its contents. Then restart Grafana.

## New versions

- **Automatic:** every day, `check-upstream.yml` looks for the newest upstream release of each line listed in `SERIES`. If that version has no release here yet, it starts a build.
- **On demand:** Actions → *Build Tizen 7 release* → *Run workflow*, then enter a version such as `12.4.17`. Untick *publish* for a trial build: the tarball is then kept only as a workflow artifact.

A build takes about 30–60 minutes. `tizen7/apply.sh` stops with an error if the upstream source no longer looks the way it expects. If that happens, the recipe needs updating and no broken build is published.

## Supported lines

| Line | Status |
|---|---|
| 12.4.x | Supported. Upstream builds it with webpack. |
| 13.x | Not supported yet. Upstream moved to rspack, pnpm and LightningCSS, and dropped the PostCSS step, so the changes below need a new port. |

## What the changes do (`tizen7/apply.sh`)

1. `.browserslistrc` targets `chrome 94`, so esbuild rewrites newer JavaScript syntax into a form Chromium 94 can run.
2. `public/app/app.ts` imports `core-js/stable`, which adds JavaScript functions Chromium 94 lacks (`structuredClone`, `findLast`, `toSorted`, `Object.groupBy` and others).
3. The PostCSS config flattens `@layer`, which needs Chrome 99. Without this, Chromium 94 drops every Table panel style. It also adds fallbacks for `light-dark()`.
4. Source maps are turned off. This only lowers build memory.

After the build, `tizen7/verify.sh` checks that no CSS file contains `@layer` and that no JavaScript uses syntax newer than ES2022. Passing this check doesn't prove that a display renders correctly.

## Build locally

    git clone --depth 1 --branch v12.4.17 https://github.com/grafana/grafana.git
    tizen7/apply.sh grafana
    cd grafana
    corepack enable
    yarn add -D @csstools/postcss-cascade-layers@6.0.2 @csstools/postcss-light-dark-function@3.0.9
    yarn install
    NO_SOURCEMAP=1 NODE_OPTIONS=--max-old-space-size=8192 yarn build
    ../tizen7/verify.sh public/build

## Known gaps on Chromium 94 (not fixed)

- `Intl.DurationFormat` needs Chrome 129. It's used in search result columns and Trace view, which can error. Dashboards don't use it.
- A few `:has()` and `subgrid` rules: small cosmetic differences, such as hover and focus styles and one alerting overlay.
- Plugins installed from the catalog aren't rebuilt by this.

## Licence

Grafana is licensed under AGPL-3.0. The images and tarballs published here are modified builds of it, and the changes are in this repo and attached to each release.
