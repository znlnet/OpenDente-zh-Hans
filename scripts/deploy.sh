#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
test ! -e .git || { echo "仅在新解压的源码目录中运行"; exit 1; }
gh auth status --hostname github.com
owner=$(gh api user --jq .login)
test "$owner" = znlnet || { echo "请切换到 znlnet"; exit 1; }
repo="$owner/OpenDente-zh-Hans"
git init -b main
git add .github .gitignore .upstream LICENSE README.md OpenDente OpenDenteHelper OpenDenteTests Shared project.yml screenshots scripts
git -c user.name="$owner" -c user.email="7299754+$owner@users.noreply.github.com" commit -m "OpenDente 简体中文版及自动发布"
gh repo create "$repo" --public --source=. --remote=origin --push
echo "https://github.com/$repo/actions"
