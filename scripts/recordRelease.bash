#!/usr/bin/env bash
#
# Copyright (c) wink.travel 2026
#
# Records what the Bamboo deployment just published to WordPress.org. It travels in the plugin bundle
# next to release.txt, clones master and runs the release.bash found there on the published commit, so
# a fix to release.bash also applies to packages built before it. It builds and publishes nothing.
#
# GH_TOKEN (required): contents and pull requests write on the repository, owned by an organisation
# admin (only admins may create release tags). Bamboo sets it from the variable
# GITHUB_PRIVATE_ACCESS_KEY_SECRET.
# Needs: git, gh, git-cliff. RECORD_REPO_URL overrides the clone URL (tests).
set -euo pipefail

REPO=wink-travel/wink-wordpress-plugin
URL="${RECORD_REPO_URL:-https://github.com/$REPO.git}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RETRY="the plugin is published, but the release was not recorded. Fix the cause and deploy the same release again."

fail() { echo "FAIL: $*" >&2; echo "FAIL: $RETRY" >&2; exit 1; }

read -r VERSION SHA <"$SCRIPT_DIR/release.txt" || fail "release.txt is missing or empty."
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && "${SHA:-}" =~ ^[0-9a-f]{40}$ ]] ||
  fail "release.txt does not hold '<version> <commit>'."
[[ -n "${GH_TOKEN:-}" ]] || fail "GH_TOKEN is not set (Bamboo variable GITHUB_PRIVATE_ACCESS_KEY_SECRET)."
export GH_TOKEN
for tool in git gh git-cliff; do
  command -v "$tool" >/dev/null 2>&1 || fail "'$tool' is not installed on this machine."
done

# The release commit and the tag are made as the token's owner, who then also authors the pull request.
OWNER="$(gh api user --jq '[.id, .login] | @tsv')" || fail "GitHub rejected the token."
IFS=$'\t' read -r OWNER_ID OWNER_LOGIN <<<"$OWNER"
[[ -n "$OWNER_ID" && -n "$OWNER_LOGIN" ]] || fail "could not tell who owns the token."

WORK="$(mktemp -d "${TMPDIR:-/tmp}/record.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
CLONE="$WORK/repo"
# The helper reads the token from the environment: it is in no URL, argv or config file.
HELPER='!f() { echo username=x-access-token; echo "password=$GH_TOKEN"; }; f'
EMAIL="${OWNER_ID}+${OWNER_LOGIN}@users.noreply.github.com"
git clone --quiet -c credential.helper= -c "credential.helper=$HELPER" \
  -c "user.name=$OWNER_LOGIN" -c "user.email=$EMAIL" -c commit.gpgsign=false -c tag.gpgsign=false \
  "$URL" "$CLONE" || fail "could not clone $REPO."
export GIT_AUTHOR_NAME="$OWNER_LOGIN" GIT_AUTHOR_EMAIL="$EMAIL"
export GIT_COMMITTER_NAME="$OWNER_LOGIN" GIT_COMMITTER_EMAIL="$EMAIL"

echo "==> Recording release $VERSION for $SHA"
(cd "$CLONE" && RELEASE_THROWAWAY_CLONE=true ./release.bash --commit "$SHA" --version "$VERSION" --yes --if-new) ||
  fail "release.bash failed; see above."
