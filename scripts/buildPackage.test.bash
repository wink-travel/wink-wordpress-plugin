#!/usr/bin/env bash
# buildPackage.bash on a throwaway repository with a stubbed git-cliff (no network).
# Run with:  /bin/bash scripts/buildPackage.test.bash
set -uo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$SRC/scripts/testlib.bash"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
isolate_git "$T"
BIN="$T/bin"; REPO="$T/repo"
mkdir -p "$BIN" "$REPO/scripts" "$REPO/includes" "$REPO/.wordpress-org" "$REPO/tests"
cat >"$BIN/git-cliff" <<'STUB'
#!/usr/bin/env bash
echo "${BUMPED:-1.6.0}"
STUB
chmod +x "$BIN/git-cliff"

cp "$SRC/scripts/buildPackage.bash" "$SRC/scripts/setVersion.bash" "$REPO/scripts/"
cp "$SRC/.distignore" "$REPO/.distignore"
echo 'deploy' >"$REPO/scripts/deployToWordPressOrg.bash"
echo 'record' >"$REPO/scripts/recordRelease.bash"
write_versions "$REPO" 1.5.0 1.5.0 1.5.0
echo '<?php' >"$REPO/includes/a.php"
echo 'icon' >"$REPO/.wordpress-org/icon.svg"
echo 'x' >"$REPO/tests/T.php"; echo 'x' >"$REPO/composer.json"; echo 'x' >"$REPO/release.bash"
git -C "$REPO" init -q -b master && git -C "$REPO" add -A && git -C "$REPO" commit -qm "feat: x"
echo 'secret' >"$REPO/untracked.txt"
SHA="$(git -C "$REPO" rev-parse HEAD)"

run() { ( cd "$T" && PATH="$BIN:$PATH" PACKAGE_REPO_URL="$REPO" /bin/bash "$REPO/scripts/buildPackage.bash" ) >"$T/out" 2>&1; rc=$?; }

run
is "exit 0" "$rc" 0
mkdir -p "$T/b" "$T/z"
tar -xzf "$REPO/package/plugin-bundle.tgz" -C "$T/b"
unzip -q "$REPO/package/wink2travel-1.6.0.zip" -d "$T/z"
is "release.txt has version and commit" "$(cat "$T/b/release.txt")" "1.6.0 $SHA"
check "plugin version stamped" " * Version:1.6.0" "$T/b/trunk/wink.php"
check "stable tag stamped" "Stable tag: 1.6.0" "$T/b/trunk/README.txt"
check "checkout left alone" " * Version:1.5.0" "$REPO/wink.php"
for f in trunk/includes/a.php assets/icon.svg deployToWordPressOrg.bash recordRelease.bash; do
  [[ -f "$T/b/$f" ]] && ok "bundle has $f" || bad "bundle has $f"
done
for f in tests composer.json release.bash scripts untracked.txt .wordpress-org .distignore; do
  [[ -e "$T/b/trunk/$f" ]] && bad "does not ship $f" || ok "does not ship $f"
done
diff -r "$T/b/trunk" "$T/z/wink2travel" >/dev/null && ok "zip equals bundle trunk" || bad "zip equals bundle trunk"

BUMPED=nonsense run
is "an unreadable version fails" "$rc" 1
[[ -e "$REPO/package/plugin-bundle.tgz" ]] && bad "a failed build leaves no bundle" || ok "a failed build leaves no bundle"
finish
