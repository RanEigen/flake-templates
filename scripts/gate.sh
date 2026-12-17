#!/usr/bin/env bash
set -euo pipefail
# Only a successful PR workflow on this exact branch and head can authorize a merge.
for ((i=0; i<160; i++)); do
  state=$(gh api "repos/$GITHUB_REPOSITORY/actions/workflows/template-tests.yml/runs?event=pull_request&head_sha=$HEAD_SHA&per_page=100" |
    jq -r --arg repo "$GITHUB_REPOSITORY" --argjson pr "$PR" '
      [.workflow_runs[] | select(.head_repository.full_name == $repo and
        .head_branch == "bot/sync-upstream" and any(.pull_requests[]; .number == $pr))]
      | max_by(.id) | .conclusion // "waiting"')
  case "$state" in
    success)
      gh pr checks "$PR" --required --json name,state |
        jq -e 'any(.[]; .name == "template-ci") and all(.[]; .state == "SUCCESS")' >/dev/null
      gh pr view "$PR" --json headRefOid,baseRefName,state,isDraft |
        jq -e --arg sha "$HEAD_SHA" '.headRefOid == $sha and .baseRefName == "main" and .state == "OPEN" and (.isDraft | not)' >/dev/null
      report=$(mktemp)
      gh pr view "$PR" --json body --jq .body |
        sed 's/Evaluation, initialization, and personal checks: pending CI/Evaluation, initialization, and personal checks: PASS/' > "$report"
      gh pr edit "$PR" --body-file "$report"
      rm -f "$report"
      gh pr merge "$PR" --auto --merge --match-head-commit "$HEAD_SHA"
      exit 0 ;;
    waiting) sleep 15 ;;
    *) echo "CI failed: $state"; exit 1 ;;
  esac
done
echo "Timed out waiting for CI"
exit 1
