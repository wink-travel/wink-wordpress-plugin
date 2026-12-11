# Shared helpers for the scripts/*.test.bash suites. Source it; end with `finish`.
pass=0; fail=0
ok()     { echo "  PASS  $1"; pass=$((pass+1)); }
bad()    { echo "  FAIL  $1"; fail=$((fail+1)); }
check()  { if grep -qF -- "$2" "$3"; then ok "$1"; else bad "$1 (want: $2)"; fi; }
refute() { if grep -qF -- "$2" "$3"; then bad "$1 (must not contain: $2)"; else ok "$1"; fi; }
is()     { if [[ "$2" == "$3" ]]; then ok "$1"; else bad "$1 (got '$2', want '$3')"; fi; }
finish() { echo; echo "passed=$pass failed=$fail"; [[ "$fail" -eq 0 ]]; }

# Keeps git away from the user's config (hooks, signing) and gives it an identity.
isolate_git() { # <work dir>
  export GIT_CONFIG_GLOBAL="$1/gitconfig" GIT_CONFIG_NOSYSTEM=1
  : >"$GIT_CONFIG_GLOBAL"
  export GIT_AUTHOR_NAME=Test GIT_AUTHOR_EMAIL=test@example.invalid
  export GIT_COMMITTER_NAME=Test GIT_COMMITTER_EMAIL=test@example.invalid
}

write_versions() { # <dir> <wink.php version> <readme Version> <readme Stable tag>
  printf '<?php\n/**\n * Plugin Name: Test\n * Version:%s\n * Author: Wink\n */\n' "$2" >"$1/wink.php"
  printf '=== wink2travel ===\nStable tag: %s\nVersion: %s\n\n== Description ==\nx\n' "$4" "$3" >"$1/README.txt"
}
