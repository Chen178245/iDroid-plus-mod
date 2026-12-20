#!/bin/sh
set -eu

REPO=${REPO:-Chen178245/iDroid-plus-mod}
BRANCH=${BRANCH:-main}
RELEASE_TAG=${RELEASE_TAG:-v0.10.3-patched}
APK="release/iDroid++-0.10.3-kernel-4.14.apk"

if ! gh auth status >/dev/null 2>&1; then
  echo "GitHub CLI is not logged in. Run: gh auth login" >&2
  exit 1
fi

git init -q
git checkout -q -B "$BRANCH"
git add .
git commit -q -m "iDroid++ 0.10.3 patched: decompiled Smali, resources and release notes"

if gh repo view "$REPO" >/dev/null 2>&1; then
  gh repo set-default "$REPO"
  git remote remove origin 2>/dev/null || true
  git remote add origin "https://github.com/$REPO.git"
  git push -u origin "$BRANCH"
else
  gh repo create "$REPO" --public --source=. --remote=origin --push
fi

gh release create "$RELEASE_TAG" "$APK" \
  --title "iDroid++ 0.10.3 patched (debug test build)" \
  --notes-file PATCHES.md
