#!/bin/bash
# One-time setup for a new app made from this template. Renames the Swift
# targets, updates app.env and Resources/Info.plist, and redraws the icon and
# DMG background with the new name.
#
# Usage: scripts/setup.sh <AppName> <bundle.id> <owner/repo>
#   e.g. scripts/setup.sh ClipKeeper com.yourcompany.clipkeeper yourname/clipkeeper
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ $# -ne 3 ]]; then
    sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'
    exit 1
fi

NEW_NAME="$1"
NEW_BUNDLE_ID="$2"
NEW_REPO="$3"

if [[ ! "$NEW_NAME" =~ ^[A-Z][A-Za-z0-9]*$ ]]; then
    echo "App name must start with a capital letter and contain only letters and digits." >&2
    exit 1
fi
if [[ ! "$NEW_BUNDLE_ID" =~ ^[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$ ]]; then
    echo "Bundle ID must be reverse-DNS, like com.yourcompany.appname." >&2
    exit 1
fi
if [[ ! "$NEW_REPO" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]]; then
    echo "Repository must be owner/name." >&2
    exit 1
fi

source app.env
OLD_NAME="$APP_NAME"

# macOS's sed by full path: `sed -i ''` below is its syntax, and GNU sed (often
# first in PATH via Homebrew) reads it differently and fails.
SED=/usr/bin/sed

move() {
    if git rev-parse --is-inside-work-tree > /dev/null 2>&1; then
        git mv "$1" "$2"
    else
        mv "$1" "$2"
    fi
}

if [[ "$NEW_NAME" != "$OLD_NAME" ]]; then
    # Rename the targets' folders first, then every reference in code.
    move "Sources/$OLD_NAME" "Sources/$NEW_NAME"
    move "Sources/${OLD_NAME}Core" "Sources/${NEW_NAME}Core"
    move "Tests/${OLD_NAME}CoreTests/${OLD_NAME}CoreTests.swift" "Tests/${OLD_NAME}CoreTests/${NEW_NAME}CoreTests.swift"
    move "Tests/${OLD_NAME}CoreTests" "Tests/${NEW_NAME}CoreTests"
    grep -rl --include='*.swift' "$OLD_NAME" Package.swift Sources Tests | while read -r FILE; do
        "$SED" -i '' "s/$OLD_NAME/$NEW_NAME/g" "$FILE"
    done
fi

PLIST=Resources/Info.plist
plutil -replace CFBundleName -string "$NEW_NAME" "$PLIST"
plutil -replace CFBundleExecutable -string "$NEW_NAME" "$PLIST"
plutil -replace CFBundleIdentifier -string "$NEW_BUNDLE_ID" "$PLIST"
plutil -replace SUFeedURL -string "https://github.com/$NEW_REPO/releases/latest/download/appcast.xml" "$PLIST"

"$SED" -i '' \
    -e "s|^APP_NAME=.*|APP_NAME=\"$NEW_NAME\"|" \
    -e "s|^BUNDLE_ID=.*|BUNDLE_ID=\"$NEW_BUNDLE_ID\"|" \
    -e "s|^GITHUB_REPO=.*|GITHUB_REPO=\"$NEW_REPO\"|" \
    app.env

# Run the test workflow on pushes to this checkout's branch (main or master).
BRANCH="$(git symbolic-ref --short HEAD 2> /dev/null || echo main)"
"$SED" -i '' -E "s/branches: \[[^]]*\]/branches: [$BRANCH]/" .github/workflows/test.yml

scripts/art/build-art.sh

echo
echo "Set up $NEW_NAME ($NEW_BUNDLE_ID, github.com/$NEW_REPO)."
echo "Next: scripts/signing/sparkle-keys.sh (see README, \"Auto-updates\")."
