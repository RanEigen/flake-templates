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
export GITHUB_REPOSITORY=owner/test PR=1 HEAD_SHA=abc
gh() {
  case "$1 $2" in
    api*) echo "{\"workflow_runs\":[{\"id\":1,\"head_repository\":{\"full_name\":\"owner/test\"},\"head_branch\":\"bot/sync-upstream\",\"pull_requests\":[{\"number\":1}],\"conclusion\":\"$RESULT\"}]}" ;;
    'pr checks') echo '[{"name":"template-ci","state":"SUCCESS"}]' ;;
    'pr view') echo '{"body":"Evaluation, initialization, and personal checks: pending CI","headRefOid":"abc","state":"OPEN","baseRefName":"main","isDraft":false}' ;;
    'pr edit') echo "$*" >edited ;;
    'pr merge') echo "$*" >requested ;;
    *) return 1 ;;
  esac
}
export -f gh
if RESULT=failure bash "$scripts/gate.sh"; then exit 1; fi
test ! -e requested
RESULT=success bash "$scripts/gate.sh"
grep -qx 'pr merge 1 --auto --merge --match-head-commit abc' requested
