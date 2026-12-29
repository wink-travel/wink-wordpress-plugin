#!/bin/bash
#
# Tests a pull request inside the build container (/work/src: the branch merged into master). Not meant to run anywhere else. See README.md.
#
set -euo pipefail

# Some tests read the repository, so it is one again. It has this one commit.
git init -q -b build
git add -Af .
git -c user.name=ci -c user.email=ci@localhost commit -q -m build

composer install --no-interaction
composer compat
composer analyse
composer test
for suite in scripts/*.test.bash; do
  echo "== $suite"
  bash "$suite"
done
