#!/usr/bin/env bash
set -euo pipefail
branch=bot/sync-upstream
if git merge-base --is-ancestor upstream/main origin/main; then
  echo 'Upstream already integrated'
  exit 0
fi
start=origin/main
if git show-ref --verify --quiet "refs/remotes/origin/$branch"; then
  start="origin/$branch"
fi
git switch -c "$branch" "$start"
merge() {
  if ! git merge --no-ff --no-edit "$1"; then
    echo "Merge failed for $1"
    git diff --name-only --diff-filter=U
    exit 1
  fi
}
if ! git merge-base --is-ancestor origin/main HEAD; then
  merge origin/main
fi
merge upstream/main
if ! git diff --quiet origin/main HEAD -- .github scripts; then
  echo "Automation changed. Manual review required."
  exit 1
fi
if ! git diff --quiet origin/main HEAD; then
  echo "candidate=$(git rev-parse HEAD)" >> "$GITHUB_OUTPUT"
fi
