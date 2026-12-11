#!/usr/bin/env bash
# recordRelease.bash against a local "GitHub" repository whose release.bash just logs its arguments.
# Run with:  /bin/bash scripts/recordRelease.test.bash
set -uo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$SRC/scripts/testlib.bash"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
isolate_git "$T"
BIN="$T/bin"; REPO="$T/repo"; BUNDLE="$T/bundle"; CALLS="$T/calls.log"; export CALLS
mkdir -p "$BIN" "$REPO" "$BUNDLE"
cat >"$BIN/gh" <<'STUB'
#!/usr/bin/env bash
[[ "$1" == api ]] && printf '42\tsomeone\n'
STUB
printf '#!/usr/bin/env bash\nexit 0\n' >"$BIN/git-cliff"
chmod +x "$BIN/gh" "$BIN/git-cliff"
cat >"$REPO/release.bash" <<'STUB'
#!/usr/bin/env bash
echo "release $* throwaway=${RELEASE_THROWAWAY_CLONE:-}" >>"$CALLS"
exit "${RELEASE_RC:-0}"
STUB
chmod +x "$REPO/release.bash"
git -C "$REPO" init -q -b master && git -C "$REPO" add -A && git -C "$REPO" commit -qm x
cp "$SRC/scripts/recordRelease.bash" "$BUNDLE/"
SHA=0123456789abcdef0123456789abcdef01234567
echo "1.6.0 $SHA" >"$BUNDLE/release.txt"
run() { : >"$CALLS"; ( cd "$T" && PATH="$BIN:$PATH" RECORD_REPO_URL="$REPO" /bin/bash "$BUNDLE/recordRelease.bash" ) >"$T/out" 2>&1; rc=$?; }

GH_TOKEN=tok-s3cr3t run
is "exit 0" "$rc" 0
check "records the published commit and version" "release --commit $SHA --version 1.6.0 --yes --if-new throwaway=true" "$CALLS"
refute "token never printed" "tok-s3cr3t" "$T/out"
GH_TOKEN= run
is "no token fails" "$rc" 1
check "says the publish happened" "is published" "$T/out"
GH_TOKEN=tok RELEASE_RC=1 run
is "a failing release.bash fails" "$rc" 1
echo garbage >"$BUNDLE/release.txt"
GH_TOKEN=tok run
is "unreadable release.txt fails" "$rc" 1
finish
