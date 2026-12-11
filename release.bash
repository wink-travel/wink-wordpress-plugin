#!/bin/bash

#
# Copyright (c) wink.travel 2026
#
# Records a release of a package that was published to WordPress.org. It does not build or publish
# anything: Bamboo packages every master commit once, and the deployment "WordPress Plugin Delivery"
# publishes a chosen package and then runs this by itself (scripts/recordRelease.bash). Running it by
# hand is only needed when that failed.
#
#   ./release.bash --commit <sha>      # record the commit that was published
#   ./release.bash ... --version X.Y.Z # the version in the package (default: git-cliff works it out)
#   ./release.bash ... --dry-run       # compute and print everything, change nothing
#   ./release.bash ... --yes           # no confirmation prompt
#   ./release.bash ... --if-new        # a commit a release already holds is not an error
#
# What it does, in order: checks that you are on master with a clean tree equal to origin/master, tags
# the commit with the bare version (for example 2.1.0), creates the GitHub release, and opens a pull
# request from release/<version> with the CHANGELOG.md entry and the version in wink.php and
# README.txt. GitHub accepts changes to master only through pull requests, so merging that one is yours
# to do; keep "[no ci]" in its squash commit title.
#
# It never pushes to master, never merges and never changes your checkout. If it fails before the tag
# is pushed it removes what it created; afterwards it prints the commands that finish the job. Pushing
# a release tag needs the right to bypass the tag ruleset (organisation admin).
#
# Needs: git, gh and git-cliff (brew install git-cliff).
#
# RELEASE_BRANCH overrides the branch it releases from (default: master).

set -euo pipefail

RELEASE_BRANCH="${RELEASE_BRANCH:-master}"
SCRIPT_DIR="$(builtin cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SHA_RE='^[0-9a-f]{7,40}$'
VERSION_RE='^[0-9]+\.[0-9]+\.[0-9]+$'
DRY_RUN=false
ASSUME_YES=false
IF_NEW=false
COMMIT_ARG=""
VERSION_ARG=""

usage() { awk 'NR < 4 { next } /^#/ { sub(/^# ?/, ""); print; next } { exit }' "$0"; }
die() {
  echo "ERROR: $*" >&2
  exit 1
}
usage_error() {
  echo "ERROR: $* (try --help)." >&2
  exit 2
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=true ;;
    --yes | -y) ASSUME_YES=true ;;
    --if-new) IF_NEW=true ;;
    --commit)
      [[ $# -ge 2 && -n "$2" ]] || usage_error "--commit needs a commit sha"
      COMMIT_ARG="$2"
      shift
      ;;
    --version)
      [[ $# -ge 2 && -n "$2" ]] || usage_error "--version needs a version"
      VERSION_ARG="$2"
      shift
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *) usage_error "unknown argument '$1'" ;;
  esac
  shift
done
[[ -n "$COMMIT_ARG" ]] || usage_error "--commit is required: the commit that was published"
[[ "$COMMIT_ARG" =~ $SHA_RE ]] || usage_error "--commit '$COMMIT_ARG' is not a commit sha"
[[ -z "$VERSION_ARG" || "$VERSION_ARG" =~ $VERSION_RE ]] || usage_error "--version must be MAJOR.MINOR.PATCH"

# --- Temporary files and what to tell the user on failure ---

TMP_DIR=""
WORKTREE=""
RELEASE_TREE=""
NEXT_VERSION=""
CHANGELOG_BRANCH=""
PR_TITLE="docs: generated changelog and updated version files [no ci]"
# checks -> local (local branch/tag may exist) -> tagged (tag on origin) -> released -> done
PHASE=checks

pr_body() { echo "Changelog and version for release ${NEXT_VERSION}. Keep [no ci] in the squash commit title."; }

report_failure() {
  case "$PHASE" in
    local)
      echo "RELEASE FAILED before anything was pushed. Nothing left this machine." >&2
      ;;
    tagged)
      echo "RELEASE FAILED with tag ${NEXT_VERSION} on origin. Running this again with --if-new finishes it." >&2
      ;;
    released)
      echo "RELEASE ${NEXT_VERSION} is published, but its changelog pull request is not open." >&2
      echo "Running this again with --if-new opens it." >&2
      ;;
  esac
}

remove_worktree() { # <path>
  [[ -n "$1" ]] || return 0
  git worktree remove --force "$1" > /dev/null 2>&1 && return 0
  rm -rf "$1"
  git worktree prune || echo "WARN: run 'git worktree prune' to forget $1." >&2
}

on_exit() {
  local code=$?
  [[ "$code" -eq 0 ]] || report_failure
  remove_worktree "$WORKTREE"
  remove_worktree "$RELEASE_TREE"
  if [[ "$code" -ne 0 && "$PHASE" == local ]]; then
    git tag -d "$NEXT_VERSION" > /dev/null 2>&1 || true
    git branch -D "$CHANGELOG_BRANCH" > /dev/null 2>&1 || true
  fi
  if [[ -n "$TMP_DIR" ]]; then rm -rf "$TMP_DIR"; fi
  exit "$code"
}
trap on_exit EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# --- Guards ---

command -v gh > /dev/null || die "the GitHub CLI (gh) is required to create the release."
command -v git-cliff > /dev/null || die "git-cliff is required (brew install git-cliff)."

current_branch=$(git rev-parse --abbrev-ref HEAD)
[[ "$current_branch" == "$RELEASE_BRANCH" ]] ||
  die "you must be on '$RELEASE_BRANCH' to release. Currently on '$current_branch'."
[[ -z "$(git status --porcelain)" ]] ||
  die "working tree is dirty. Commit or stash your changes before releasing."

echo "==> Checking '$RELEASE_BRANCH' matches origin/$RELEASE_BRANCH..."
git fetch --quiet --tags origin
[[ "$(git rev-parse HEAD)" == "$(git rev-parse "origin/$RELEASE_BRANCH")" ]] ||
  die "local '$RELEASE_BRANCH' differs from origin/$RELEASE_BRANCH. Pull or push first."

TARGET_SHA="$(git rev-parse --verify --quiet "${COMMIT_ARG}^{commit}")" ||
  die "commit '${COMMIT_ARG}' is not in this repository."
TARGET_SHORT="${TARGET_SHA:0:10}"
git merge-base --is-ancestor "$TARGET_SHA" "origin/$RELEASE_BRANCH" ||
  die "commit ${TARGET_SHORT} is not on origin/${RELEASE_BRANCH}."

# --- Is there anything to record? ---

# Releases are bare-semver or v-prefixed semver tags (cliff.toml: tag_pattern).
# Sorted by the number: git's own version sort puts every v-prefixed tag above the bare ones.
PREV_TAG=$(git tag --list | grep -E '^v?[0-9]+\.[0-9]+\.[0-9]+$' | sed -E 's/^(v?)(.*)$/\2 \1\2/' |
  sort -t. -k1,1n -k2,2n -k3,3n | tail -n 1 | cut -d' ' -f2 || true)

# git-cliff reads the commits of HEAD. A detached worktree at the target keeps commits newer than it
# out of the version and the changelog.
cliff_at_target() { (builtin cd "$WORKTREE" && git cliff "$@"); }

add_target_worktree() {
  TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/release.XXXXXX")"
  WORKTREE="$TMP_DIR/tree"
  git worktree add --quiet --detach "$WORKTREE" "$TARGET_SHA"
  SECTION="$TMP_DIR/section.md"
}

# write_section <git-cliff range args...>
write_section() {
  cliff_at_target "$@" --strip header --output "$SECTION"
  [[ -s "$SECTION" ]] || die "git-cliff produced no changelog entry for ${NEXT_VERSION}."
}

commit_release_files() ( # a subshell, so the caller stays in the main checkout
  builtin cd "$RELEASE_TREE"
  /bin/bash "$SCRIPT_DIR/scripts/setVersion.bash" . "$NEXT_VERSION"
  # The new section goes below the title block and above the previous release; nothing else changes.
  awk -v sec="$SECTION" '
    !done && /^## / { while ((getline line < sec) > 0) print line; print ""; done = 1 }
    { print }
    END { if (!done) { print ""; while ((getline line < sec) > 0) print line } }
  ' CHANGELOG.md > "$TMP_DIR/CHANGELOG.md"
  cp "$TMP_DIR/CHANGELOG.md" CHANGELOG.md
  git add wink.php README.txt CHANGELOG.md
  git commit --quiet -m "$PR_TITLE"
)

# The release commit goes on its own branch in a temporary worktree.
create_changelog_branch() {
  RELEASE_TREE="$TMP_DIR/release"
  git worktree add --quiet -b "$CHANGELOG_BRANCH" "$RELEASE_TREE" "origin/$RELEASE_BRANCH"
  # Called on its own line: after "|| die" or in an "if", set -e would be off inside it.
  commit_release_files
}

open_pr() {
  gh pr create --base "$RELEASE_BRANCH" --head "$CHANGELOG_BRANCH" --title "$PR_TITLE" --body "$(pr_body)"
}

# A run that tagged the release may have failed before its changelog pull request was opened.
ensure_changelog_pr() { # <tag>
  local open
  NEXT_VERSION="$1"
  CHANGELOG_BRANCH="release/${NEXT_VERSION}"
  if grep -qF "## [${NEXT_VERSION}]" CHANGELOG.md; then return 0; fi
  open="$(gh pr list --head "$CHANGELOG_BRANCH" --state open --json number --jq '.[].number')" ||
    die "could not look up the changelog pull request of ${NEXT_VERSION}."
  [[ -z "$open" ]] || return 0
  if [[ "$DRY_RUN" == true ]]; then
    echo "==> Dry run: would open the missing changelog pull request for ${NEXT_VERSION}."
    return 0
  fi
  if [[ -z "$(git ls-remote --heads origin "$CHANGELOG_BRANCH")" ]]; then
    git branch -D "$CHANGELOG_BRANCH" > /dev/null 2>&1 || true
    add_target_worktree
    write_section --tag "$NEXT_VERSION" --current
    create_changelog_branch
    git push --quiet -u origin "$CHANGELOG_BRANCH"
  fi
  open_pr
  echo "==> Opened the missing changelog pull request for ${NEXT_VERSION}. Merge it."
}

# --if-new on a commit a release already holds. A tag on exactly this commit gets whatever a failed run
# left out (GitHub release, changelog pull request); anything else needs nothing.
repair_or_skip() {
  local tag view
  tag="$(git tag --points-at "$TARGET_SHA" --sort=-v:refname | grep -E "$VERSION_RE" | head -n 1 || true)"
  if [[ -z "$tag" ]]; then
    echo "Commit ${TARGET_SHORT} is already part of a release; nothing to record."
    return 0
  fi
  if ! view="$(gh release view "$tag" 2>&1)"; then
    [[ "$view" == *"release not found"* ]] || die "could not look up release ${tag}: ${view}"
    if [[ "$DRY_RUN" == true ]]; then
      echo "==> Dry run: would create the missing GitHub release ${tag}."
    else
      gh release create "$tag" --verify-tag --generate-notes
      echo "==> Created the missing GitHub release ${tag}."
    fi
  fi
  # Only the latest release: an older one's version must not be written over a newer one.
  [[ "$tag" != "$PREV_TAG" ]] || ensure_changelog_pr "$tag"
  echo "Release ${tag} is recorded."
}

if [[ -n "$PREV_TAG" ]] && git merge-base --is-ancestor "$TARGET_SHA" "$PREV_TAG"; then
  [[ "$IF_NEW" == true ]] || die "commit ${TARGET_SHORT} is already part of release ${PREV_TAG}."
  repair_or_skip
  exit 0
fi

add_target_worktree

NEXT_VERSION="$VERSION_ARG"
if [[ -z "$NEXT_VERSION" ]]; then
  NEXT_VERSION=$(cliff_at_target --bumped-version | tail -n 1 | sed 's/^v//')
  [[ "$NEXT_VERSION" =~ $VERSION_RE ]] || die "could not determine the next version (git-cliff printed '${NEXT_VERSION}')."
fi

# Only commits that cliff.toml leaves out since the last release: the version does not move.
if [[ "$IF_NEW" == true && "$NEXT_VERSION" == "${PREV_TAG#v}" ]]; then
  echo "No releasable commit since ${PREV_TAG}; nothing to record."
  exit 0
fi
git rev-parse --verify --quiet "refs/tags/$NEXT_VERSION" > /dev/null &&
  die "tag '$NEXT_VERSION' already exists on another commit."

CHANGELOG_BRANCH="release/${NEXT_VERSION}"
git rev-parse --verify --quiet "refs/heads/${CHANGELOG_BRANCH}" > /dev/null &&
  die "local branch '${CHANGELOG_BRANCH}' already exists. Open its pull request, or delete it."
remote_branch=$(git ls-remote --heads origin "$CHANGELOG_BRANCH") || die "could not list the branches on origin."
[[ -z "$remote_branch" ]] || die "branch '${CHANGELOG_BRANCH}' already exists on origin. Merge or delete it."

echo ""
echo "Target commit:    ${TARGET_SHORT} $(git log -1 --format=%s "$TARGET_SHA")"
echo "Previous release: ${PREV_TAG:-none}"
echo "This release:     ${NEXT_VERSION}"
echo ""

if [[ "$DRY_RUN" == true ]]; then
  echo "==> Dry run: nothing was changed. A real run would tag ${TARGET_SHORT} as ${NEXT_VERSION}, create the"
  echo "    GitHub release and open a pull request from ${CHANGELOG_BRANCH}."
  exit 0
fi

if [[ "$ASSUME_YES" != true ]]; then
  confirm=""
  read -rp "Record release ${NEXT_VERSION}? [y/N] " confirm || confirm=""
  [[ "$confirm" == "y" || "$confirm" == "Y" ]] || {
    echo "Release aborted."
    exit 0
  }
fi

# --- Release commit ---

write_section --tag "$NEXT_VERSION" --unreleased
PHASE=local
create_changelog_branch

# --- Tag, GitHub release, pull request ---

echo "==> Tagging ${TARGET_SHORT} as ${NEXT_VERSION}..."
git tag -a "$NEXT_VERSION" -m "$NEXT_VERSION" "$TARGET_SHA"
git push --quiet origin "refs/tags/${NEXT_VERSION}"
PHASE=tagged

echo "==> Creating GitHub release..."
gh release create "$NEXT_VERSION" -F "$SECTION" --verify-tag --latest
PHASE=released

echo "==> Opening the changelog pull request..."
git push --quiet -u origin "$CHANGELOG_BRANCH"
open_pr
PHASE=done

echo "==> Release ${NEXT_VERSION} recorded for ${TARGET_SHORT}. Merge the pull request above."
