#!/usr/bin/env bash
# release.bash on a throwaway repository with a local bare origin and stub gh / git-cliff.
# Run with:  /bin/bash scripts/release.test.bash
set -uo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$SRC/scripts/testlib.bash"
T="$(cd "$(mktemp -d)" && pwd -P)"; trap 'rm -rf "$T"' EXIT
isolate_git "$T"
BIN="$T/bin"; ORIGIN="$T/origin.git"; CLONE="$T/clone"; CALLS="$T/calls.log"; export CALLS
mkdir -p "$BIN"
cat >"$BIN/git-cliff" <<'STUB'
#!/usr/bin/env bash
echo "git-cliff head=$(git rev-parse HEAD) args=$*" >>"$CALLS"
case " $* " in *" --bumped-version "*) echo "${BUMPED:-1.6.0}"; exit 0 ;; esac
out=""; prev=""; tag=""
for a in "$@"; do [[ "$prev" == --output ]] && out="$a"; [[ "$prev" == --tag ]] && tag="$a"; prev="$a"; done
printf '## [%s] - today\n\n- something\n' "$tag" >"$out"
STUB
cat >"$BIN/gh" <<'STUB'
#!/usr/bin/env bash
echo "gh $*" >>"$CALLS"
[[ "${GH_MODE:-ok}" == no_release && "$1 $2" == "release view" ]] && { echo "release not found" >&2; exit 1; }
[[ "${GH_MODE:-ok}" == create_fail && "$1 $2" == "release create" ]] && { echo "HTTP 502" >&2; exit 1; }
[[ "${OPEN_PR:-0}" == 1 && "$1 $2" == "pr list" ]] && echo 7
[[ "${GH_MODE:-ok}" == pr_fail && "$1" == pr ]] && { echo "gh: no pull request" >&2; exit 1; }
exit 0
STUB
chmod +x "$BIN/git-cliff" "$BIN/gh"
g()  { git -C "$CLONE" "$@"; }
go() { git -C "$ORIGIN" "$@"; }

fresh() { # a master with release 1.5.0, then TARGET, then one newer commit
  rm -rf "$ORIGIN" "$CLONE"; : >"$CALLS"
  git init -q --bare -b master "$ORIGIN"
  git clone -q "$ORIGIN" "$CLONE" 2>/dev/null
  mkdir -p "$CLONE/scripts"
  cp "$SRC/release.bash" "$CLONE/"; cp "$SRC/scripts/setVersion.bash" "$CLONE/scripts/"
  write_versions "$CLONE" 1.5.0 1.5.0 1.5.0
  printf '# changelog\n\n## 1.5.0\n\n- old history\n' >"$CLONE/CHANGELOG.md"
  g add -A; g commit -qm "chore: old"; g tag v1.4.0
  echo base >"$CLONE/base"; g add base; g commit -qm "chore: base"; g tag -a 1.5.0 -m 1.5.0
  echo a >"$CLONE/a"; g add a; g commit -qm "feat: a"; TARGET="$(g rev-parse HEAD)"
  echo b >"$CLONE/b"; g add b; g commit -qm "feat: b"
  g push -q origin master 1.5.0 v1.4.0 2>/dev/null
}
run() { ( cd "$CLONE" && PATH="$BIN:$PATH" /bin/bash ./release.bash "$@" ) >"$T/out" 2>&1; rc=$?; }
tag_commit() { go rev-parse --verify --quiet "refs/tags/$1^{commit}"; }

echo "== 1. records the named commit =="
fresh; MASTER="$(go rev-parse master)"
run --commit "$TARGET" --version 1.6.0 --yes
is "exit 0" "$rc" 0
is "tags the target, not HEAD" "$(tag_commit 1.6.0)" "$TARGET"
is "master untouched" "$(go rev-parse master)" "$MASTER"
check "creates the GitHub release" "gh release create 1.6.0" "$CALLS"
check "opens the pull request" "gh pr create --base master --head release/1.6.0" "$CALLS"
go show release/1.6.0:wink.php >"$T/f"; check "branch carries the version" " * Version:1.6.0" "$T/f"
go show release/1.6.0:CHANGELOG.md >"$T/f"
check "new changelog section" "## [1.6.0]" "$T/f"
check "older history kept" "- old history" "$T/f"
check "changelog generated at the target" "head=$TARGET" "$CALLS"
go log -1 --format=%s release/1.6.0 >"$T/f"; check "commit skips CI" "[no ci]" "$T/f"
is "checkout stays on master" "$(g rev-parse --abbrev-ref HEAD)" master

echo "== 2. without --version git-cliff decides =="
fresh; BUMPED=1.7.0 run --commit "$TARGET" --yes
is "tag 1.7.0" "$(tag_commit 1.7.0)" "$TARGET"

echo "== 3. recording the same release again =="
fresh; run --commit "$TARGET" --version 1.6.0 --yes
: >"$CALLS"; run --commit "$TARGET" --version 1.6.0 --yes --if-new
is "--if-new: exit 0" "$rc" 0
refute "creates nothing" "gh release create" "$CALLS"
: >"$CALLS"; GH_MODE=no_release run --commit "$TARGET" --version 1.6.0 --yes --if-new
check "repairs a missing GitHub release" "gh release create 1.6.0" "$CALLS"
run --commit "$TARGET" --yes
is "without --if-new it is an error" "$rc" 1

echo "== 4. refusals =="
fresh; run --yes
is "--commit is required" "$rc" 2
run --commit "$TARGET" --version v1.6.0 --yes
is "bad --version" "$rc" 2
run --commit 0123456789 --yes
is "unknown commit" "$rc" 1
run --commit "$TARGET" --dry-run
is "dry run: exit 0" "$rc" 0
is "dry run tags nothing" "$(tag_commit 1.6.0)" ""
echo dirty >"$CLONE/a"; run --commit "$TARGET" --yes
is "dirty tree" "$rc" 1

echo "== 5. nothing releasable =="
fresh; run --commit "$TARGET" --version 1.5.0 --yes --if-new
is "exit 0" "$rc" 0
refute "no release" "gh release create" "$CALLS"

echo "== 7. a retry finishes what a failed run left out =="
fresh; GH_MODE=create_fail run --commit "$TARGET" --version 1.6.0 --yes
is "first run fails" "$rc" 1
g branch -qD release/1.6.0 2>/dev/null
: >"$CALLS"; GH_MODE=no_release run --commit "$TARGET" --version 1.6.0 --yes --if-new
is "retry: exit 0" "$rc" 0
check "creates the GitHub release" "gh release create 1.6.0" "$CALLS"
check "opens the pull request" "gh pr create --base master --head release/1.6.0" "$CALLS"
go show release/1.6.0:CHANGELOG.md >"$T/f"; check "with the changelog entry" "## [1.6.0]" "$T/f"
: >"$CALLS"; OPEN_PR=1 run --commit "$TARGET" --yes --if-new
refute "an open pull request is left alone" "gh pr create" "$CALLS"
g fetch -q origin; g merge -q --ff-only origin/release/1.6.0; g push -q origin master; go branch -qD release/1.6.0
: >"$CALLS"; run --commit "$TARGET" --yes --if-new
refute "a merged changelog needs nothing" "gh pr create" "$CALLS"

echo "== 6. a failed pull request says how to finish =="
fresh; GH_MODE=pr_fail run --commit "$TARGET" --version 1.6.0 --yes
is "exit 1" "$rc" 1
check "says how to finish" "--if-new opens it" "$T/out"
is "tag is on origin" "$(tag_commit 1.6.0)" "$TARGET"
finish
