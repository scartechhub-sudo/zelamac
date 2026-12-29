#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Usage: Tools/sync-upstream.sh v3.4.8
# Merges a Vorssaint release into the current branch. The release is first
# given ZelaMac's identity on its own branch (upstream-rebranded), so renamed
# text does not conflict every week. Safe to run again after a conflict.
# Exit codes: 0 merged, 3 already up to date, 4 conflicts to resolve by hand.
set -euo pipefail
cd "$(dirname "$0")/.."
tag="$1"
branch=upstream-rebranded
git diff --quiet && git diff --cached --quiet || { echo "Commit or stash your changes first." >&2; exit 1; }
git rev-parse -q --verify "refs/heads/$branch" >/dev/null || git branch "$branch" "origin/$branch"
number="${tag#v}"

if [[ "$(git log -1 --format=%s "$branch")" != "Vorssaint $tag "* ]]; then
git fetch --no-tags https://github.com/vorssaint/vorssaint-utils.git "refs/tags/$tag"
source_commit="$(git rev-parse 'FETCH_HEAD^{commit}')"
work="$(mktemp -d)"
trap 'git worktree remove --force "$work/tree" 2>/dev/null || true; rm -rf "$work"' EXIT
git worktree add --quiet "$work/tree" "$branch"
git -C "$work/tree" rm -rqf .
git -C "$work/tree" checkout "$source_commit" -- .
# Workflows, brand images and funding links are never taken from upstream.
git -C "$work/tree" rm -rqf --ignore-unmatch .github docs/assets docs/demo.gif ReleaseAssets
cp Tools/zela-rebrand.py "$work/rebrand.py"
mkdir -p "$work/tree/Tools"; cp "$work/rebrand.py" "$work/tree/Tools/zela-rebrand.py"
python3 -I "$work/tree/Tools/zela-rebrand.py" --vendor
rm "$work/tree/Tools/zela-rebrand.py"
git -C "$work/tree" add -A
git -C "$work/tree" commit --quiet -m "Vorssaint $tag ($source_commit), rebranded"
fi

if ! git merge-base --is-ancestor "$branch" HEAD; then
    git merge --no-ff --no-commit "$branch" || true
    # CHANGELOG.md tells ZelaMac's own story, so upstream's edits to it stay out.
    git checkout --quiet HEAD -- CHANGELOG.md
    if [[ -n "$(git ls-files --unmerged)" ]]; then
        echo "Resolve the conflicts, commit, and run this again to set the version:" >&2
        git diff --name-only --diff-filter=U >&2
        exit 4
    fi
    git commit --quiet -m "Merge Vorssaint $tag"
fi
if grep -qF "Vorssaint $number." CHANGELOG.md; then echo "Already at $tag"; exit 3; fi

# A new patch version, with an entry to be reviewed in the pull request.
version="$(python3 -I - "$tag" <<'PY'
import datetime, re, sys
from pathlib import Path
plist, log = Path("Resources/Info.plist"), Path("CHANGELOG.md")
text = plist.read_text()
key = lambda name: re.compile(rf"(<key>{name}</key>\s*<string>)([^<]*)(</string>)")
major, minor, patch = map(int, key("CFBundleShortVersionString").search(text)[2].split("."))
version = f"{major}.{minor}.{patch + 1}"
text = key("CFBundleShortVersionString").sub(rf"\g<1>{version}\g<3>", text)
text = key("CFBundleVersion").sub(lambda m: m[1] + str(int(m[2]) + 1) + m[3], text)
plist.write_text(text)
entry = (f"## [Unreleased]\n\n## [{version}] - {datetime.date.today()}\n\n### Summary\n"
         f"Brings the fixes and improvements from Vorssaint {sys.argv[1].lstrip('v')}. See the original notes at "
         f"https://github.com/vorssaint/vorssaint-utils/releases/tag/{sys.argv[1]}\n")
notes = log.read_text()
assert notes.count("## [Unreleased]\n") == 1
log.write_text(notes.replace("## [Unreleased]\n", entry, 1))
print(version)
PY
)"
git commit --quiet -m "Version $version" Resources/Info.plist CHANGELOG.md
echo "Merged $tag as $version"
