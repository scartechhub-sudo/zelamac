#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Run once, before publishing: Tools/first-history.sh
# Creates two branches with a shared origin, without the original project's
# full history: `upstream-rebranded` holds Vorssaint as it was when ZelaMac
# started, and `main` holds ZelaMac on top of it. The working files stay as
# they are. Commits use the name and email set for this repository.
set -euo pipefail
cd "$(dirname "$0")/.."
base=21781ee
tag=v3.4.7
[[ "$(git config --local user.email || true)" == *@users.noreply.github.com ]] \
    || { echo "Set a GitHub noreply address first: git config --local user.email ID+NAME@users.noreply.github.com" >&2; exit 1; }
git rev-parse -q --verify refs/heads/upstream-rebranded >/dev/null && { echo "Already done." >&2; exit 1; }
source_commit="$(git rev-parse "$base^{commit}")"
work="$(mktemp -d)"
trap 'git worktree remove --force "$work/tree" 2>/dev/null || true; rm -rf "$work"' EXIT

git worktree add --quiet --detach "$work/tree" "$source_commit"
git -C "$work/tree" checkout --quiet --orphan upstream-rebranded
git -C "$work/tree" rm -rqf --ignore-unmatch .github docs/assets docs/demo.gif ReleaseAssets
cp Tools/zela-rebrand.py "$work/tree/Tools/zela-rebrand.py"
python3 -I "$work/tree/Tools/zela-rebrand.py" --vendor
rm "$work/tree/Tools/zela-rebrand.py"
git -C "$work/tree" add -A
git -C "$work/tree" commit --quiet -m "Vorssaint $tag ($source_commit), rebranded"

# ZelaMac's files, committed on top through an index of their own.
export GIT_INDEX_FILE="$work/index"
git add -A
tree="$(git write-tree)"
commit="$(git commit-tree "$tree" -p upstream-rebranded -m "ZelaMac 1.0.0" \
    -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>")"
unset GIT_INDEX_FILE
git update-ref refs/heads/zelamac-main "$commit"
echo "Created upstream-rebranded and zelamac-main. Publish them as upstream-rebranded and main."
