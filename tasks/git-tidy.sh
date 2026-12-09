#!/usr/bin/env bash
# Delete the local branches whose pull request was merged on GitHub, and the
# worktrees that have them checked out. A branch counts as merged only when
# `gh` says its PR was merged: after a squash or rebase merge, git itself
# sees the branch as unmerged, and a branch whose remote is gone may also
# belong to a PR that was closed without a merge.
#
#   mise run git:tidy            delete
#   mise run git:tidy -- -n      only list what it would delete
set -euo pipefail

dry_run=false
[ "${1:-}" = "-n" ] && dry_run=true

git rev-parse --git-dir >/dev/null 2>&1 || { echo "Not in a git repository." >&2; exit 1; }
command -v gh >/dev/null || { echo "Needs gh, to ask GitHub which pull requests were merged." >&2; exit 1; }

git fetch --prune --quiet
# Drop the records of worktrees whose folder is already gone.
if $dry_run; then git worktree prune --dry-run --verbose; else git worktree prune; fi

here=$(git rev-parse --show-toplevel)
# Branch -> the worktree that has it checked out.
declare -A worktree_of=()
path=""
while IFS= read -r line; do
  case "$line" in
    "worktree "*) path=${line#worktree } ;;
    "branch refs/heads/"*) worktree_of[${line#branch refs/heads/}]=$path ;;
  esac
done < <(git worktree list --porcelain)

while read -r branch track; do
  [ "$track" = "[gone]" ] || continue
  if [ -z "$(gh pr list --head "$branch" --state merged --json number --jq '.[0].number' 2>/dev/null)" ]; then
    echo "keep    $branch: no merged pull request"
    continue
  fi
  wt=${worktree_of[$branch]:-}
  if [ "$wt" = "$here" ]; then
    echo "keep    $branch: checked out here, switch to another branch first"
    continue
  fi
  if [ -n "$wt" ] && [ -n "$(git -C "$wt" status --porcelain)" ]; then
    echo "keep    $branch: $wt has uncommitted changes"
    continue
  fi
  if $dry_run; then
    echo "would delete $branch${wt:+ and the worktree $wt}"
    continue
  fi
  [ -n "$wt" ] && git worktree remove "$wt"
  git branch -D --quiet "$branch"
  echo "deleted $branch${wt:+ and the worktree $wt}"
done < <(git for-each-ref --format='%(refname:short) %(upstream:track)' refs/heads)
