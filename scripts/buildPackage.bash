#!/usr/bin/env bash
#
# Copyright (c) wink.travel 2026
#
# Builds the one package that gets deployed: the committed files of HEAD minus .distignore, with the
# next release version (git-cliff, from the commits since the latest tag) written into them.
#
# Writes into package/ (git-ignored):
#   plugin-bundle.tgz            trunk/, assets/, release.txt ("<version> <commit>") and the publish
#                                and record scripts. The Bamboo deployment needs nothing else.
#   wink2travel-<version>.zip    the same plugin files, installable by hand in WordPress.
#
# Needs: git, git-cliff, rsync, zip. Tags are fetched from the public repository (no credential);
# PACKAGE_REPO_URL overrides it (tests).
set -euo pipefail

fail() { echo "FAIL: $*" >&2; exit 1; }

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO_URL="${PACKAGE_REPO_URL:-https://github.com/wink-travel/wink-wordpress-plugin.git}"
OUT="$REPO_ROOT/package"

for tool in git git-cliff rsync zip; do
  command -v "$tool" >/dev/null 2>&1 || fail "'$tool' is not installed on this machine."
done
cd "$REPO_ROOT"
rm -rf "$OUT"

# The version comes from the history since the latest tag, so both must be complete.
if [[ "$(git rev-parse --is-shallow-repository)" == true ]]; then
  git fetch --quiet --unshallow "$REPO_URL" || fail "could not fetch the history."
fi
git fetch --quiet --tags --force "$REPO_URL" || fail "could not fetch the release tags."

VERSION="$(git cliff --bumped-version | tail -n 1 | sed 's/^v//')"
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "could not determine the version (git-cliff printed '$VERSION')."
COMMIT="$(git rev-parse HEAD)"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
SOURCE="$WORK/source"; BUNDLE="$WORK/bundle"; ZIP="$WORK/zip"
mkdir -p "$SOURCE" "$BUNDLE/trunk" "$BUNDLE/assets" "$ZIP/wink2travel" "$OUT"

# Only committed files: nothing left in the working directory can ship.
git archive HEAD | tar -x -C "$SOURCE"
rsync -a --exclude-from="$SOURCE/.distignore" "$SOURCE/" "$BUNDLE/trunk/"
if [[ -d "$SOURCE/.wordpress-org" ]]; then
  rsync -a "$SOURCE/.wordpress-org/" "$BUNDLE/assets/"
fi
/bin/bash "$SOURCE/scripts/setVersion.bash" "$BUNDLE/trunk" "$VERSION"
cp "$SOURCE/scripts/deployToWordPressOrg.bash" "$SOURCE/scripts/recordRelease.bash" "$BUNDLE/"
echo "$VERSION $COMMIT" >"$BUNDLE/release.txt"

cp -R "$BUNDLE/trunk/." "$ZIP/wink2travel/"
(cd "$ZIP" && zip -qr "$OUT/wink2travel-${VERSION}.zip" wink2travel)
tar -czf "$OUT/plugin-bundle.tgz" -C "$BUNDLE" .

echo "Packaged ${VERSION} (commit ${COMMIT}) into ${OUT}:"
ls "$OUT"
