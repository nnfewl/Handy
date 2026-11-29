# Handy — Prebuilt Arch Linux Package (Fork)

Automated fork of [cjpais/Handy](https://github.com/cjpais/Handy) that keeps `main` in sync with upstream and publishes an Arch Linux build of every upstream release. Installing never compiles on your machine. The PKGBUILD downloads the prebuilt tarball from this repo's [Releases](../../releases).

## How it works

```
sync-fork ─┐
detect-upstream → build-arch → release → cleanup
```

Runs daily at 06:00 UTC and on demand:

1. **Sync**: fast-forward `main` to `cjpais/Handy` `main` and mirror upstream `v*` tags. Upstream's own workflows are kept disabled in this fork. If `main` ever has commits upstream doesn't, it stops and opens an issue instead of force-pushing.
2. **Detect**: compare upstream's latest stable release with this fork's `linux-v*` releases.
3. **Build**: `archlinux:base-devel` container. Check out the upstream tag, apply `patches/*.patch` (none today), then `bun run tauri build --bundles deb` to get upstream's install layout. The result is linked against Arch's own libraries.
4. **Release**: GitHub release `linux-vX.Y.Z` with `handy-X.Y.Z-arch-x86_64.tar.zst`, `SHA256SUMS` and a shared-library report. CI bumps `pkgver`/`sha256sums` in the PKGBUILD.
5. **Cleanup**: keep the 5 most recent releases.

## Install (Arch)

```bash
git clone https://github.com/nnfewl/Handy.git handy-pkg   # default branch: pipeline
cd handy-pkg
yay -Bi .          # or: makepkg -si
```

### Update

```bash
cd handy-pkg
git pull
yay -Bi .          # or: makepkg -si
```

Builds are linked against the current Arch repos (it's a rolling-release build), so keep the system up to date (`yay -Syu`) before installing. Each release's `deps-report.txt` lists the exact libraries it links.

The package is named `handy-fork-bin` (it `provides=handy` and conflicts with the AUR `handy` / `handy-bin`). The name is unique on purpose, so `yay -Syu` never swaps it for an AUR package of the same name.

Handy's in-app self-updater is disabled for this package, because updates come through pacman.

## Patches

To carry changes on top of upstream, drop `*.patch` files (made with `git diff` / `git format-patch` against the upstream tag) into `patches/`. They are applied in name order with `git apply --3way` before every build. Don't commit to `main`: it's a mirror.

## Branches

| Branch | Purpose |
|--------|---------|
| `pipeline` | CI workflow, scripts, patches, PKGBUILD (default branch) |
| `main` | Mirror of `cjpais/Handy` `main`, fast-forwarded by CI |

## Maintenance

```bash
# Re-run now / rebuild the current version
gh workflow run arch-release.yml --repo nnfewl/Handy --ref pipeline
gh workflow run arch-release.yml --repo nnfewl/Handy --ref pipeline -f force_rebuild=true
```

`SYNC_PAT` secret: a classic PAT with `repo` + `workflow` scopes. It is needed because pushing upstream commits that touch `.github/workflows/` is refused for the default `GITHUB_TOKEN`.
