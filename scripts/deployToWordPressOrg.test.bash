#!/usr/bin/env bash
# deployToWordPressOrg.bash against a stubbed `svn` (no network, no WordPress.org). rsync is real, so
# what ships and what does not is checked on real files.
# Run with:  /bin/bash scripts/deployToWordPressOrg.test.bash
set -uo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
CALLS="$T/calls.log"; STDIN_LOG="$T/stdin.log"; TRUNK_LIST="$T/trunk.list"; ASSETS_LIST="$T/assets.list"
export CALLS STDIN_LOG TRUNK_LIST ASSETS_LIST
BIN="$T/bin"
mkdir -p "$BIN"
source "$SRC/scripts/testlib.bash"
# Bamboo exports its global variables, the real SVN credentials included, into every build. Drop them
# so the script only ever sees the credentials each case sets.
unset bamboo_WORDPRESS_SVN_USERNAME bamboo_WORDPRESS_SVN_PASSWORD

# --- a fixture package, as buildPackage.bash lays it out ------------------------------------------
PKG="$T/pkg"; mkdir -p "$PKG/trunk/includes" "$PKG/assets"
cp "$SRC/scripts/deployToWordPressOrg.bash" "$PKG/"
set_package() { # <wink.php version> <readme Version> <readme Stable tag> [release.txt version]
  write_versions "$PKG/trunk" "$1" "$2" "$3"
  echo "${4:-1.5.3} 0123456789abcdef0123456789abcdef01234567" >"$PKG/release.txt"
}
set_package 1.5.3 1.5.3 1.5.3
echo '<?php' >"$PKG/trunk/includes/a.php"
echo 'icon' >"$PKG/assets/icon-128x128.png"
echo '<svg/>' >"$PKG/assets/icon.svg"
SCRIPT="$PKG/deployToWordPressOrg.bash"

# --- stubs -----------------------------------------------------------------------------------------
cat >"$BIN/svn" <<'STUB'
#!/usr/bin/env bash
echo "svn $*" >>"$CALLS"
case "$1" in
  --version) if [[ "${OLD_SVN:-0}" == 1 ]]; then echo 1.9.7; else echo "${SVN_VERSION:-1.15.0}"; fi; exit 0 ;;
  ls) [[ "${LS_FAIL:-0}" == 1 ]] && exit 1; echo "1.4.0/"; [[ "${TAG_EXISTS:-0}" == 1 ]] && echo "1.5.3/"; exit 0 ;;
  checkout)
    dest="${@: -1}"
    for a in "$@"; do case "$a" in --*) ;; *) last="$a" ;; esac; done
    dest="$last"; mkdir -p "$dest/trunk" "$dest/assets" "$dest/tags"
    [[ "${STALE:-0}" == 1 ]] && echo old >"$dest/trunk/stale.php"
    [[ -n "${LIVE:-}" ]] && printf 'Stable tag: %s\n' "$LIVE" >"$dest/trunk/README.txt"
    [[ "${LIVE_SAME:-0}" == 1 ]] && cp -R "$PKG_TRUNK/." "$dest/trunk/"
    exit 0 ;;
  status)
    [[ "${STALE:-0}" == 1 && ! -f trunk/stale.php ]] && echo "!       trunk/stale.php"
    [[ "${CHANGES:-1}" == 1 ]] && echo "A       trunk/wink.php"
    exit 0 ;;
  commit)
    cat >"$STDIN_LOG"
    (cd trunk && find . -type f | sort >"$TRUNK_LIST"); (cd assets && find . -type f | sort >"$ASSETS_LIST")
    exit 0 ;;
  copy) cat >>"$STDIN_LOG"; exit 0 ;;
  export)
    for a in "$@"; do case "$a" in --*) ;; *) last="$a" ;; esac; done
    cp -R "$PKG_TRUNK" "$last"
    [[ "${TAG_DIFFERS:-0}" == 1 ]] && echo other >"$last/includes/a.php"
    exit 0 ;;
esac
exit 0
STUB
chmod +x "$BIN/svn"

export PKG_TRUNK="$PKG/trunk"
rc_is() { if [[ "$(cat "$2")" == "$3" ]]; then ok "$1"; else bad "$1 (rc=$(cat "$2"), want $3)"; fi; }
URL=https://plugins.svn.wordpress.org/wink2travel

run() { local out="$1"; shift
  : >"$CALLS"; : >"$STDIN_LOG"; rm -f "$TRUNK_LIST" "$ASSETS_LIST"
  ( cd "$T" && PATH="$BIN:$PATH" SVN_URL="$URL" /bin/bash "$SCRIPT" "$@" ) >"$out" 2>&1
  echo $? >"${out}.rc"
}
export WORDPRESS_SVN_USERNAME=wink2travel-deployer WORDPRESS_SVN_PASSWORD=s3cr3t-PW-value

echo "== 1. happy path =="
run "$T/a" --package "$PKG"
rc_is  "exit 0" "$T/a.rc" 0
check  "commits trunk and assets once" "svn commit -m Release 1.5.3" "$CALLS"
n="$(grep -c '^svn commit ' "$CALLS")"; [[ "$n" == 1 ]] && ok "exactly one commit" || bad "exactly one commit ($n)"
check  "tags by server-side copy" "svn copy ${URL}/trunk ${URL}/tags/1.5.3 -m Tag 1.5.3" "$CALLS"
check  "non-interactive, no auth cache" "--non-interactive --no-auth-cache" "$CALLS"
check  "username passed" "--username wink2travel-deployer" "$CALLS"
check  "password read from stdin" "--password-from-stdin" "$CALLS"
refute "password never on a command line" "s3cr3t-PW-value" "$CALLS"
refute "password never printed" "s3cr3t-PW-value" "$T/a"
check  "password reached svn on stdin" "s3cr3t-PW-value" "$STDIN_LOG"
check  "plugin files ship" "./wink.php" "$TRUNK_LIST"
check  "readme ships" "./README.txt" "$TRUNK_LIST"
check  "includes ship" "./includes/a.php" "$TRUNK_LIST"
check  "icons go to assets" "./icon-128x128.png" "$ASSETS_LIST"
check  "svg icon goes to assets" "./icon.svg" "$ASSETS_LIST"
check  "png mime type set" "svn:mime-type image/png assets/icon-128x128.png" "$CALLS"
check  "svg mime type set" "svn:mime-type image/svg+xml assets/icon.svg" "$CALLS"
n_commit="$(grep -n '^svn commit ' "$CALLS" | cut -d: -f1)"; n_copy="$(grep -n '^svn copy ' "$CALLS" | cut -d: -f1)"
[[ "$n_commit" -lt "$n_copy" ]] && ok "tag only after the trunk commit" || bad "tag only after the trunk commit"

echo "== 2. files removed from the source are removed from trunk =="
STALE=1 run "$T/b" --package "$PKG"
rc_is  "exit 0" "$T/b.rc" 0
check  "svn rm of the vanished file" "svn rm --force --quiet trunk/stale.php" "$CALLS"
refute "stale file not in the committed trunk" "stale.php" "$TRUNK_LIST"

echo "== 3. version mismatches publish nothing =="
set_package 1.5.2 1.5.3 1.5.3
run "$T/c" --package "$PKG"
rc_is  "wink.php disagrees: exit 1" "$T/c.rc" 1
check  "names the file" "wink.php Version says '1.5.2'" "$T/c"
[[ -s "$CALLS" ]] && bad "svn untouched (wink.php)" || ok "svn untouched (wink.php)"
set_package 1.5.3 1.5.3 1.5.2
run "$T/c2" --package "$PKG"
rc_is  "Stable tag disagrees: exit 1" "$T/c2.rc" 1
check  "names Stable tag" "README.txt Stable tag says '1.5.2'" "$T/c2"
[[ -s "$CALLS" ]] && bad "svn untouched (Stable tag)" || ok "svn untouched (Stable tag)"
set_package 1.5.3 1.5.3 1.5.3

echo "== 3b. a second Version line in the readme does not break the check =="
printf '=== wink2travel ===\nStable tag: 1.5.3\nVersion: 1.5.3\n\n== Changelog ==\nVersion: 1.4.0 (history)\nStable tag: 1.4.0\n' >"$PKG/trunk/README.txt"
run "$T/c3" --package "$PKG" --dry-run
rc_is  "first match wins, exit 0" "$T/c3.rc" 0
set_package 1.5.3 1.5.3 1.5.3

echo "== 4. a published tag is permanent =="
TAG_EXISTS=1 TAG_DIFFERS=1 run "$T/d" --package "$PKG"
rc_is  "a different published version: exit 1" "$T/d.rc" 1
check  "says so" "already exists" "$T/d"
refute "no commit" "svn commit" "$CALLS"
refute "no checkout" "svn checkout" "$CALLS"
TAG_EXISTS=1 run "$T/d2" --package "$PKG"
rc_is  "the identical published version: exit 0" "$T/d2.rc" 0
check  "says nothing to publish" "already published" "$T/d2"
refute "no commit" "svn commit" "$CALLS"
refute "no tag" "svn copy" "$CALLS"

echo "== 4b. an older build cannot downgrade WordPress.org =="
LIVE=1.6.0 run "$T/d3" --package "$PKG"
rc_is  "exit 1" "$T/d3.rc" 1
check  "says why" "older than 1.6.0" "$T/d3"
refute "no commit" "svn commit" "$CALLS"
refute "no tag" "svn copy" "$CALLS"
LIVE=1.5.10 run "$T/d4" --package "$PKG"
rc_is  "versions compare as numbers (1.5.3 < 1.5.10)" "$T/d4.rc" 1
LIVE_SAME=1 CHANGES=0 run "$T/d5" --package "$PKG"
rc_is  "same version without a tag, identical (retry) is allowed" "$T/d5.rc" 0
check  "creates the missing tag" "svn copy" "$CALLS"
LIVE=1.5.3 run "$T/d7" --package "$PKG"
rc_is  "another package for a half-published version: exit 1" "$T/d7.rc" 1
check  "says to deploy the first one" "different package" "$T/d7"
refute "no commit" "svn commit" "$CALLS"
LS_FAIL=1 run "$T/d8" --package "$PKG"
rc_is  "cannot list the tags: exit 1" "$T/d8.rc" 1
refute "no commit" "svn commit" "$CALLS"
refute "no tag" "svn copy" "$CALLS"
LIVE=1.4.9 run "$T/d6" --package "$PKG"
rc_is  "a newer version is allowed" "$T/d6.rc" 0

echo "== 5. credentials and arguments =="
( unset WORDPRESS_SVN_PASSWORD; run "$T/e" --package "$PKG" ); run_rc="$(cat "$T/e.rc")"
[[ "$run_rc" == 1 ]] && ok "missing password fails" || bad "missing password fails (rc=$run_rc)"
check  "names the variables" "WORDPRESS_SVN_USERNAME and WORDPRESS_SVN_PASSWORD" "$T/e"
[[ -s "$CALLS" ]] && bad "svn untouched without credentials" || ok "svn untouched without credentials"
( unset WORDPRESS_SVN_USERNAME WORDPRESS_SVN_PASSWORD; export bamboo_WORDPRESS_SVN_USERNAME=bamboo-user bamboo_WORDPRESS_SVN_PASSWORD=bamboo-pw; run "$T/e2" --package "$PKG" )
rc_is  "Bamboo's bamboo_ spelling works" "$T/e2.rc" 0
check  "uses the Bamboo username" "--username bamboo-user" "$CALLS"
run "$T/f"
check  "--package required" "--package is required" "$T/f"
set_package 1.5.3 1.5.3 1.5.3 v1.5.3
run "$T/f2" --package "$PKG"
check  "bare semver only" "must be MAJOR.MINOR.PATCH" "$T/f2"
set_package 1.5.3 1.5.3 1.5.3
run "$T/f3" --package "$PKG" --bogus
check  "unknown option" "unexpected argument '--bogus'" "$T/f3"
OLD_SVN=1 run "$T/g" --package "$PKG"
rc_is  "old svn fails" "$T/g.rc" 1
check  "says why" "too old" "$T/g"
refute "an old svn changes nothing" "svn checkout" "$CALLS"
for v in 1.10.0 1.14.5 1.15.0 2.0.0; do
  SVN_VERSION=$v run "$T/g_$v" --package "$PKG" --dry-run
  rc_is  "svn $v is accepted" "$T/g_$v.rc" 0
done
SVN_VERSION=garbage run "$T/g2" --package "$PKG" --dry-run
rc_is  "an unreadable svn version fails" "$T/g2.rc" 1

echo "== 6. dry run =="
( unset WORDPRESS_SVN_USERNAME WORDPRESS_SVN_PASSWORD; run "$T/h" --package "$PKG" --dry-run )
rc_is  "needs no credentials, exit 0" "$T/h.rc" 0
check  "reads the SVN" "svn checkout" "$CALLS"
refute "commits nothing" "svn commit" "$CALLS"
refute "tags nothing" "svn copy" "$CALLS"
check  "says dry run" "Dry run" "$T/h"

echo "== 6b. dry run against an already published version only warns =="
TAG_EXISTS=1 TAG_DIFFERS=1 run "$T/h2" --package "$PKG" --dry-run
rc_is  "exit 0" "$T/h2.rc" 0
check  "warns" "WARN:" "$T/h2"
refute "still commits nothing" "svn commit" "$CALLS"

echo "== 7. trunk already current: only the tag is made =="
CHANGES=0 run "$T/i" --package "$PKG"
rc_is  "exit 0" "$T/i.rc" 0
refute "no trunk commit" "svn commit" "$CALLS"
check  "tag still created" "svn copy ${URL}/trunk ${URL}/tags/1.5.3" "$CALLS"

finish
