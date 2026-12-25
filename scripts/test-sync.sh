#!/usr/bin/env bash
set -euo pipefail
scripts=$PWD/scripts
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export GITHUB_OUTPUT="$tmp/output"
cd "$tmp"
git init -q -b main
git config user.name Test
git config user.email test@example.invalid
seq 10 >file
git add file
git commit -qm common
git branch official
sed -i '1s/.*/personal/' file
git commit -qam personal
git update-ref refs/remotes/origin/main HEAD
git update-ref refs/remotes/upstream/main official
bash "$scripts/merge.sh"
test ! -s output
git switch official
sed -i '10s/.*/upstream/' file
git commit -qam upstream
git update-ref refs/remotes/upstream/main HEAD
bash "$scripts/merge.sh"
test -s output
test "$(git rev-parse HEAD^1)" = "$(git rev-parse main)"
test "$(git rev-parse HEAD^2)" = "$(git rev-parse official)"
grep -qx personal file
grep -qx upstream file
echo manual >resolution
git add resolution
git commit -qm manual
git update-ref refs/remotes/origin/bot/sync-upstream HEAD
git branch -m saved
git switch main
echo next >extra
git add extra
git commit -qm next
git update-ref refs/remotes/origin/main HEAD
bash "$scripts/merge.sh"
git merge-base --is-ancestor saved HEAD
test -e resolution && test -e extra
git branch -m second
git switch official
sed -i '1s/.*/conflict/' file
git commit -qam conflict
git update-ref refs/remotes/upstream/main HEAD
: >output
if bash "$scripts/merge.sh"; then exit 1; fi
test ! -s output
test "$(git diff --name-only --diff-filter=U)" = file
test "$(git rev-parse main)" = "$(git rev-parse origin/main)"
