#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
cd "$repo_root"

alejandra --exclude result .

# Keep the nixos-rebuild output symlink out of git, even if it was staged earlier.
git rm -r --cached --ignore-unmatch result result-* >/dev/null

git add -A

if git diff --cached --quiet; then
  echo "Nothing to commit."
else
  git commit -m "$(date '+%Y-%m-%d %H:%M:%S')"
fi

git push -u origin HEAD
