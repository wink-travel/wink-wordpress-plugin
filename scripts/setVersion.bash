#!/usr/bin/env bash
#
# Copyright (c) wink.travel 2026
#
# Writes a version into the places WordPress reads it: `Version` in wink.php and `Version` and
# `Stable tag` in README.txt. Used by buildPackage.bash (into the package) and release.bash (into the
# changelog pull request).
#
# Usage: scripts/setVersion.bash <plugin dir> <MAJOR.MINOR.PATCH>
set -euo pipefail

fail() { echo "FAIL: $*" >&2; exit 1; }

[[ $# -eq 2 ]] || fail "usage: setVersion.bash <plugin dir> <MAJOR.MINOR.PATCH>"
DIR="$1"; VERSION="$2"
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "version must be MAJOR.MINOR.PATCH, got '$VERSION'"

sed -i.bak -e "s/^Version:.*/Version: ${VERSION}/" -e "s/^Stable tag:.*/Stable tag: ${VERSION}/" "$DIR/README.txt"
sed -i.bak -e "s/^\( \* Version:[[:space:]]*\).*/\1${VERSION}/" "$DIR/wink.php"
rm -f "$DIR/README.txt.bak" "$DIR/wink.php.bak"

grep -q "^Version: ${VERSION}\$" "$DIR/README.txt" || fail "could not set Version in README.txt."
grep -q "^Stable tag: ${VERSION}\$" "$DIR/README.txt" || fail "could not set Stable tag in README.txt."
grep -q "^ \* Version:[[:space:]]*${VERSION}\$" "$DIR/wink.php" || fail "could not set Version in wink.php."
