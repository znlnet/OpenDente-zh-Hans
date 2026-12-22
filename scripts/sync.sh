#!/bin/bash
set -euo pipefail
base=$(cat .upstream)
[[ $base =~ ^[a-f0-9]{40}$ ]]
git fetch --no-tags https://github.com/killerk3emstar/OpenDente.git refs/heads/main
next=${1:-$(git rev-parse FETCH_HEAD)}
[[ $next =~ ^[a-f0-9]{40}$ ]]
git merge-base --is-ancestor "$base" "$next"
git merge-base --is-ancestor "$next" FETCH_HEAD
if [[ $next != "$base" ]]; then
  if ! git diff --quiet "$base" "$next" -- .github scripts .upstream .gitmodules; then
    echo "上游更改了自动化配置，请人工审查。" >&2
    exit 1
  fi
  git diff --binary --no-renames "$base" "$next" | git apply --index --3way --allow-empty
  echo "$next" > .upstream
  git add .upstream
fi
