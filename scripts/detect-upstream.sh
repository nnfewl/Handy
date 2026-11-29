#!/usr/bin/env bash
# detect-upstream.sh
#
# Finds the latest stable (non-draft, non-prerelease) release on cjpais/Handy
# and decides whether a new Arch build is needed, i.e. whether this fork
# already has a `linux-v<version>` release for it.
#
# Outputs are written to $GITHUB_OUTPUT in key=value form.
#
# Required env:
#   GH_TOKEN       - GitHub token with read access to upstream + fork releases
#   GH_REPO        - this fork (owner/name); gh release commands target it
#   FORCE_REBUILD  - (optional) "true" to rebuild even if the release exists

set -euo pipefail

UPSTREAM_REPO="${UPSTREAM_REPO:-cjpais/Handy}"
FORCE_REBUILD="${FORCE_REBUILD:-false}"

# `gh release view` with no tag returns the repo's "Latest" release, which
# GitHub never assigns to drafts or prereleases.
latest_tag=$(gh release view -R "$UPSTREAM_REPO" --json tagName --jq .tagName)

if [[ ! "$latest_tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "ERROR: unexpected latest upstream tag '${latest_tag}' on ${UPSTREAM_REPO}" >&2
  exit 1
fi

upstream_version="${latest_tag#v}"
echo "latest upstream release: $latest_tag (version $upstream_version)"

release_tag="linux-v${upstream_version}"
release_exists=false
if gh release view "$release_tag" --json tagName >/dev/null 2>&1; then
  release_exists=true
  echo "release $release_tag already exists"
else
  echo "no release found for $release_tag"
fi

should_build=false
if [[ "$release_exists" == "false" || "$FORCE_REBUILD" == "true" ]]; then
  should_build=true
fi

{
  echo "upstream-tag=${latest_tag}"
  echo "upstream-version=${upstream_version}"
  echo "release-tag=${release_tag}"
  echo "release-exists=${release_exists}"
  echo "should-build=${should_build}"
} | tee -a "${GITHUB_OUTPUT:-/dev/stdout}"
