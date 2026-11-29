#!/usr/bin/env bash
# build-arch.sh
#
# Builds Handy from an upstream source checkout on Arch Linux and packs the
# install tree (usr/...) into a tarball that the PKGBUILD extracts as-is.
#
# Runs in CI inside an archlinux:base-devel container. It uses Tauri's deb
# bundler only to get upstream's exact Linux install layout (binary,
# /usr/lib/Handy resources + transcribe-cpp libs, desktop file, icons); the
# .deb itself is discarded.
#
# Usage:
#   build-arch.sh <src-dir> <version> <out-dir>

set -euo pipefail

SRC="$(realpath "${1:?Usage: build-arch.sh <src-dir> <version> <out-dir>}")"
VERSION="${2:?version required (e.g. 0.10.2)}"
OUT="$(realpath -m "${3:?output directory required}")"
ARCH="$(uname -m)"
TARBALL="$OUT/handy-${VERSION}-arch-${ARCH}.tar.zst"

mkdir -p "$OUT"
cd "$SRC"

echo "=== bun install"
bun install --frozen-lockfile

echo "=== tauri build (deb layout, no updater artifacts / signing)"
# createUpdaterArtifacts=false: skip minisign-signed updater bundles, which
# would otherwise require upstream's private TAURI_SIGNING_PRIVATE_KEY.
bun run tauri build --bundles deb \
  --config '{"bundle":{"createUpdaterArtifacts":false}}'

shopt -s nullglob
data_dirs=("${CARGO_TARGET_DIR:-src-tauri/target}"/release/bundle/deb/Handy_"${VERSION}"_*/data)
shopt -u nullglob
if [[ ${#data_dirs[@]} -ne 1 ]]; then
  echo "ERROR: expected one deb data dir for ${VERSION}, found ${#data_dirs[@]}" >&2
  ls -la "${CARGO_TARGET_DIR:-src-tauri/target}"/release/bundle/deb/ >&2 || true
  exit 1
fi
DATA="${data_dirs[0]}"

echo "=== staging install tree from $DATA"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
cp -a "$DATA/usr" "$STAGE/"

install -Dm644 LICENSE "$STAGE/usr/share/licenses/handy/LICENSE"

desktop="$STAGE/usr/share/applications/Handy.desktop"
if [[ -f "$desktop" ]]; then
  # Menu category (Tauri leaves it empty).
  if ! grep -q '^Categories=.*Utility' "$desktop"; then
    sed -i 's/^Categories=/Categories=Utility;/' "$desktop"
  fi
  # Upstream's self-updater would try to install upstream's .deb with dpkg if
  # dpkg happens to be installed. Updates come from pacman/yay instead.
  sed -i 's/^Exec=handy/Exec=env HANDY_DISABLE_UPDATER=1 handy/' "$desktop"
fi

echo "=== install tree"
(cd "$STAGE" && find usr -type f | sort)

echo "=== shared libraries needed by ELF files (for PKGBUILD depends)"
find "$STAGE/usr" -type f -exec sh -c 'file -b "$1" | grep -q ELF' _ {} \; -print0 \
  | xargs -0 -r readelf -d 2>/dev/null \
  | awk -F'[][]' '/NEEDED/ {print $2}' | sort -u > "$OUT/needed-libs.txt"
while read -r lib; do
  # Libraries shipped inside the package itself (transcribe-cpp, ggml).
  if find "$STAGE/usr" -name "$lib" -print -quit | grep -q .; then
    echo "$lib (bundled)"
  else
    owner=$(pacman -Qqo "/usr/lib/$lib" 2>/dev/null || echo "?")
    echo "$lib -> $owner"
  fi
done < "$OUT/needed-libs.txt" | tee "$OUT/deps-report.txt"

echo "=== packing $TARBALL"
tar --zstd --owner=0 --group=0 --numeric-owner -cf "$TARBALL" -C "$STAGE" usr
ls -lh "$TARBALL"
