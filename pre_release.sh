#!/usr/bin/env bash
# Bumps the version in version.go, moves the CHANGELOG's Unreleased section
# under a new dated version heading, commits, and tags the release.
#
# Usage: ./pre_release.sh <new-version>   e.g. ./pre_release.sh 0.2.0
set -euo pipefail

NEW_VERSION="${1:?usage: pre_release.sh <version>, e.g. pre_release.sh 0.2.0}"

if ! [[ "$NEW_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "version must be semver, e.g. 0.2.0" >&2
  exit 1
fi

if [[ -n "$(git status --porcelain)" ]]; then
  echo "working tree is dirty, commit or stash changes first" >&2
  exit 1
fi

DATE="$(date +%Y-%m-%d)"

sed -i.bak -E "s/return \"[0-9]+\.[0-9]+\.[0-9]+\"/return \"${NEW_VERSION}\"/" version.go
rm -f version.go.bak

python3 - "$NEW_VERSION" "$DATE" <<'PYEOF'
import sys

version, date = sys.argv[1], sys.argv[2]
path = "CHANGELOG.md"

with open(path) as f:
    content = f.read()

content = content.replace(
    "## [Unreleased]",
    f"## [Unreleased]\n\n## [{version}] - {date}",
    1,
)

with open(path, "w") as f:
    f.write(content)
PYEOF

git add version.go CHANGELOG.md
git commit -m "chore: release v${NEW_VERSION}"
git tag -m "v${NEW_VERSION}" "v${NEW_VERSION}"

echo "Tagged v${NEW_VERSION}. Push with: git push origin main --tags"
