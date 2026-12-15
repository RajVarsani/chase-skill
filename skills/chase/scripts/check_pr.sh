#!/usr/bin/env bash
# Usage: check_pr.sh <pr-url-or-number> [owner/repo]
# Prints done | open. Exit 0 on a clear answer, 2 if the PR cannot be read.
set -u
pr="${1:?pr url or number}"; repo="${2:-}"
args=(pr view "$pr" --json state,reviewDecision -q '.state + " " + (.reviewDecision // "")')
[ -n "$repo" ] && args+=(--repo "$repo")
out=$(gh "${args[@]}" 2>/dev/null) || { echo error; exit 2; }
case "$out" in
  MERGED*|CLOSED*|*APPROVED) echo done ;;
  *) echo open ;;
esac
