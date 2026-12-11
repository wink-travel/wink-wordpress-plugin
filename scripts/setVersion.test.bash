#!/usr/bin/env bash
# Run with:  /bin/bash scripts/setVersion.test.bash
set -uo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SRC/testlib.bash"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT

write_versions "$T" 1.0.0 1.0.0 1.0.0
/bin/bash "$SRC/setVersion.bash" "$T" 2.3.4 >"$T/out" 2>&1
is "exit 0" "$?" 0
check "wink.php" " * Version:2.3.4" "$T/wink.php"
check "readme Version" "Version: 2.3.4" "$T/README.txt"
check "readme Stable tag" "Stable tag: 2.3.4" "$T/README.txt"

/bin/bash "$SRC/setVersion.bash" "$T" v2.3.4 >"$T/out" 2>&1
is "rejects a non-semver version" "$?" 1
printf 'no header\n' >"$T/wink.php"
/bin/bash "$SRC/setVersion.bash" "$T" 2.3.5 >"$T/out" 2>&1
is "fails when a header is missing" "$?" 1
check "names the file" "wink.php" "$T/out"
finish
