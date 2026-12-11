#!/usr/bin/env bash
#
# Copyright (c) wink.travel 2026
#
# Publishes a package built by buildPackage.bash to the WordPress.org plugin SVN
# (https://plugins.svn.wordpress.org/wink2travel):
#   1. trunk/   the package's trunk/
#   2. assets/  the package's assets/ (icons, banners, screenshots)
#   3. tags/<version>  a server-side copy of trunk, made only after the trunk commit succeeded
#
# Usage: deployToWordPressOrg.bash --package <dir> [--dry-run]
#
#   --package   the unpacked plugin-bundle.tgz. The version comes from its release.txt and must equal
#               `Version` in wink.php and both `Version` and `Stable tag` in README.txt, or nothing is
#               touched: WordPress serves the `Stable tag` from trunk's README.txt.
#   --dry-run   check out, sync and show what would be committed; commit nothing, tag nothing. Needs
#               no credentials (the SVN is publicly readable).
#
# Credentials come from the environment, never from arguments or files: WORDPRESS_SVN_USERNAME and
# WORDPRESS_SVN_PASSWORD (the Bamboo global variables of the same name, which Bamboo exports as
# bamboo_WORDPRESS_SVN_USERNAME / bamboo_WORDPRESS_SVN_PASSWORD; both spellings are read). The password
# reaches svn on stdin (--password-from-stdin), so it is not in any process listing, and it is never
# echoed. svn's own credential cache is off (--no-auth-cache).
#
# SVN_URL overrides the repository URL (used by the tests).
#
# A tag in the SVN is permanent. If tags/<version> exists and matches the package, there is nothing to
# publish (so a deployment can be repeated); if it differs, the script stops. A version older than the
# one WordPress.org serves is refused, so an old package cannot downgrade users. Re-running after a
# failure BETWEEN the trunk commit and the tag copy is safe: only the tag is created.
#
# Needs: svn >= 1.10 (brew install subversion) and rsync. bash 3.2 compatible.
set -euo pipefail
set +x

SVN_URL="${SVN_URL:-https://plugins.svn.wordpress.org/wink2travel}"
USAGE='usage: deployToWordPressOrg.bash --package <dir> [--dry-run]'

PACKAGE=""
DRY_RUN=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --package)
      [[ $# -ge 2 ]] || { echo "FAIL: --package requires a value"; exit 1; }
      PACKAGE="$2"; shift 2 ;;
    --dry-run)
      DRY_RUN=1; shift ;;
    *)
      echo "FAIL: unexpected argument '$1'"; echo "$USAGE"; exit 1 ;;
  esac
done

[[ -n "$PACKAGE" ]] || { echo "FAIL: --package is required"; echo "$USAGE"; exit 1; }
[[ -f "$PACKAGE/release.txt" && -d "$PACKAGE/trunk" && -d "$PACKAGE/assets" ]] || {
  echo "FAIL: '${PACKAGE}' is not a plugin package (release.txt, trunk/, assets/)"; exit 1
}
PACKAGE="$(cd "$PACKAGE" && pwd)"
read -r VERSION _ <"$PACKAGE/release.txt"
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || {
  echo "FAIL: the version in release.txt must be MAJOR.MINOR.PATCH, got '${VERSION}'"; exit 1
}

SVN_USERNAME="${WORDPRESS_SVN_USERNAME:-${bamboo_WORDPRESS_SVN_USERNAME:-}}"
SVN_PASSWORD="${WORDPRESS_SVN_PASSWORD:-${bamboo_WORDPRESS_SVN_PASSWORD:-}}"
if [[ "$DRY_RUN" -eq 0 && ( -z "$SVN_USERNAME" || -z "$SVN_PASSWORD" ) ]]; then
  echo "FAIL: WORDPRESS_SVN_USERNAME and WORDPRESS_SVN_PASSWORD must be set (Bamboo global variables)"
  exit 1
fi

# --- The release version must be in the files WordPress reads --------------------------------------

header_value() { # <file> <sed pattern that captures the value in \1>; the first match wins
  # No `| head -n 1`: under pipefail it kills sed with SIGPIPE when a file has a second match.
  local out nl=$'\n'
  out="$(sed -n "$2" "$1" | tr -d '\r')"
  out="${out%%"$nl"*}"
  printf '%s\n' "${out%"${out##*[![:space:]]}"}"
}
PLUGIN_VERSION="$(header_value "$PACKAGE/trunk/wink.php" 's/^ \* Version:[[:space:]]*\(.*\)$/\1/p')"
README_VERSION="$(header_value "$PACKAGE/trunk/README.txt" 's/^Version:[[:space:]]*\(.*\)$/\1/p')"
README_STABLE="$(header_value "$PACKAGE/trunk/README.txt" 's/^Stable tag:[[:space:]]*\(.*\)$/\1/p')"
for pair in "wink.php Version:${PLUGIN_VERSION}" "README.txt Version:${README_VERSION}" "README.txt Stable tag:${README_STABLE}"; do
  found="${pair#*:}"
  if [[ "$found" != "$VERSION" ]]; then
    echo "FAIL: ${pair%%:*} says '${found}' but the release is '${VERSION}' — nothing published."
    echo "      buildPackage.bash writes the version; build the package again."
    exit 1
  fi
done

for tool in svn rsync; do
  command -v "$tool" >/dev/null 2>&1 || { echo "FAIL: '${tool}' is not installed on this machine"; exit 1; }
done
# --password-from-stdin arrived in svn 1.10. Compare the version rather than grepping `svn help`: under
# pipefail, `grep -q` closing the pipe early made the pipeline fail even when the option was there.
SVN_VERSION="$(svn --version --quiet 2>/dev/null | head -n 1 || true)"
SVN_MAJOR="${SVN_VERSION%%.*}"
SVN_REST="${SVN_VERSION#*.}"
SVN_MINOR="${SVN_REST%%.*}"
if ! [[ "$SVN_MAJOR" =~ ^[0-9]+$ && "$SVN_MINOR" =~ ^[0-9]+$ ]] || (( SVN_MAJOR < 1 || (SVN_MAJOR == 1 && SVN_MINOR < 10) )); then
  echo "FAIL: svn '${SVN_VERSION}' is too old or unreadable (needs 1.10+ for --password-from-stdin) — nothing published."
  exit 1
fi

SVN_FLAGS="--non-interactive --no-auth-cache"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

svn_auth() { # <svn args...>: run svn with the credentials on stdin
  printf '%s\n' "$SVN_PASSWORD" | svn "$@" --username "$SVN_USERNAME" --password-from-stdin $SVN_FLAGS
}

# A tag is permanent. Check before anything is changed.
# "Absent" must not be confused with "could not tell": copying onto an existing tag would nest trunk
# inside it. So list the tags and stop if that fails.
TAGS="$(svn ls "${SVN_URL}/tags" $SVN_FLAGS)" || { echo "FAIL: could not list ${SVN_URL}/tags. Nothing changed."; exit 1; }
TAG_EXISTS=0
if grep -qxF "${VERSION}/" <<<"$TAGS"; then
  TAG_EXISTS=1
  svn export --quiet "${SVN_URL}/tags/${VERSION}" "$WORK/published" $SVN_FLAGS
  if diff -r "$PACKAGE/trunk" "$WORK/published" >/dev/null 2>&1; then
    echo "${VERSION} is already published and identical to this package; nothing to publish."
    exit 0
  fi
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "WARN: ${SVN_URL}/tags/${VERSION} already exists with other content; a real run would stop here."
  else
    echo "FAIL: ${SVN_URL}/tags/${VERSION} already exists with other content — build a new package. Nothing changed."
    exit 1
  fi
fi

echo "==> Checking out ${SVN_URL} (trunk and assets)..."
svn checkout --depth immediates "$SVN_URL" "$WORK/svn" $SVN_FLAGS >/dev/null
cd "$WORK/svn"
mkdir -p trunk assets
svn update --set-depth infinity trunk assets $SVN_FLAGS >/dev/null

version_lt() { # <a> <b>: true when version a is lower than version b
  local IFS=. i
  local -a a=($1) b=($2)
  for i in 0 1 2; do
    (( 10#${a[i]} < 10#${b[i]} )) && return 0
    (( 10#${a[i]} > 10#${b[i]} )) && return 1
  done
  return 1
}
LIVE_VERSION=""
if [[ -f trunk/README.txt ]]; then
  LIVE_VERSION="$(header_value trunk/README.txt 's/^Stable tag:[[:space:]]*\(.*\)$/\1/p')"
fi
if [[ "$LIVE_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] && version_lt "$VERSION" "$LIVE_VERSION"; then
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "WARN: ${VERSION} is older than ${LIVE_VERSION}, which WordPress.org serves; a real run would stop here."
  else
    echo "FAIL: ${VERSION} is older than ${LIVE_VERSION}, which WordPress.org serves. Nothing changed."
    exit 1
  fi
fi

# Trunk at this version without a tag is a half-finished publish: only that same package may finish it.
if [[ "$TAG_EXISTS" -eq 0 && "$LIVE_VERSION" == "$VERSION" ]] && ! diff -r -x .svn "$PACKAGE/trunk" trunk >/dev/null 2>&1; then
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "WARN: trunk holds ${VERSION} from a different package; a real run would stop here."
  else
    echo "FAIL: trunk already holds ${VERSION} from a different package. Deploy that release again to finish it. Nothing changed."
    exit 1
  fi
fi

echo "==> Syncing trunk from the package..."
rsync -a --delete --exclude=.svn "$PACKAGE/trunk/" trunk/

echo "==> Syncing assets from the package..."
rsync -a --delete --exclude=.svn "$PACKAGE/assets/" assets/

svn add --force --parents --quiet trunk assets
# Files that vanished from the source are still versioned in the working copy ("!" in status).
svn status | sed -n 's/^![[:space:]]*//p' | while IFS= read -r gone; do
  svn rm --force --quiet "$gone"
done

# WordPress.org serves assets by MIME type; svn guesses wrongly for new binaries.
# For an .svg svn prints "'image/svg+xml' is a binary mime-type but file ... looks like text". That
# warning is expected and harmless: the type is what WordPress.org needs to render the icon, and the
# only cost is that svn will not diff or merge that one file as text.
for f in assets/*.png assets/*.jpg assets/*.jpeg assets/*.svg assets/*.gif; do
  [[ -f "$f" ]] || continue
  case "$f" in
    *.png) mime=image/png ;;
    *.jpg | *.jpeg) mime=image/jpeg ;;
    *.svg) mime=image/svg+xml ;;
    *.gif) mime=image/gif ;;
  esac
  svn propset --quiet svn:mime-type "$mime" "$f"
done

CHANGES="$(svn status | wc -l | tr -d ' ')"
echo "==> ${CHANGES} change(s) to commit to trunk/assets:"
svn status | sed 's/^/    /'

if [[ "$DRY_RUN" -eq 1 ]]; then
  echo
  echo "Dry run: nothing committed and tags/${VERSION} not created."
  exit 0
fi

if [[ "$CHANGES" -gt 0 ]]; then
  echo "==> Committing trunk and assets..."
  svn_auth commit -m "Release ${VERSION}"
else
  echo "==> trunk and assets already match this checkout; only the tag is missing."
fi

echo "==> Tagging ${VERSION} (server-side copy of trunk)..."
svn_auth copy "${SVN_URL}/trunk" "${SVN_URL}/tags/${VERSION}" -m "Tag ${VERSION}"

echo "Published ${VERSION} to ${SVN_URL}"
