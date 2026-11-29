# Handy Fork Pipeline

## Branches

| Branch | Purpose |
|--------|---------|
| `pipeline` | CI/CD workflow, scripts, patches, PKGBUILD — default branch (orphan, no upstream history) |
| `main` | Mirror of upstream `cjpais/Handy` `main`; CI fast-forwards it, never force-pushes |

## Key files

- `.github/workflows/arch-release.yml` — sync-fork ‖ detect → build-arch → release → cleanup
- `scripts/detect-upstream.sh` — latest stable upstream release vs. existing `linux-v*` release
- `scripts/build-arch.sh` — runs in `archlinux:base-devel`; `tauri build --bundles deb` (no updater artifacts), stages `data/usr`, adds LICENSE, sets `Categories=Utility;` and `HANDY_DISABLE_UPDATER=1` in the desktop file, writes `deps-report.txt`, packs `handy-VER-arch-x86_64.tar.zst`
- `scripts/cleanup-releases.sh` — keeps 5 most recent `linux-*` releases
- `patches/*.patch` — optional fork changes applied with `git apply --3way` onto the upstream tag
- `PKGBUILD` — `handy-fork-bin`; downloads the release tarball, no compilation

## Rules

- The workflow file is deliberately not named `release.yml`: upstream's `main` has one, and workflows are keyed by path.
- The sync job disables every workflow except `arch-release.yml`, because upstream's `main-build.yml` etc. would run on each sync push.
- After a release, compare `deps-report.txt` with `depends=()` in the PKGBUILD whenever upstream changes native deps.
- `pkgver` must match the latest release. CI bumps `pkgver`/`pkgrel`/`sha256sums` on each successful build.

## Pushing

```bash
eval $(ssh-agent -s) && ssh-add ~/.ssh/github_rsa
```
