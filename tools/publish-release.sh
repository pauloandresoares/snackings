#!/usr/bin/env bash
# Manual fallback for .github/workflows/release.yml: builds the tag's APK with this machine's debug key, takes the
# notes from CHANGELOG.md and creates the GitHub release.
# Usage: tools/publish-release.sh v0.1.0
set -euo pipefail
TAG="${1:?usage: $0 vX.Y.Z}"
VERSION="${TAG#v}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'git -C "$ROOT" worktree remove --force "$WORK/src" >/dev/null 2>&1 || true; rm -rf "$WORK"' EXIT

command -v gh >/dev/null || { echo "ERROR: gh not found" >&2; exit 1; }
git -C "$ROOT" rev-parse -q --verify "refs/tags/$TAG" >/dev/null || { echo "ERROR: tag $TAG not found" >&2; exit 1; }
if gh release view "$TAG" >/dev/null 2>&1; then echo "Release $TAG already exists."; exit 0; fi

git -C "$ROOT" worktree add -q --detach "$WORK/src" "$TAG"
"$WORK/src/tools/build-apk.sh"
APK="$WORK/src/builds/snackings-$VERSION.apk"
[ -s "$APK" ] || { echo "ERROR: APK version does not match tag $TAG" >&2; exit 1; }

awk -v v="$VERSION" '$0 ~ "^## \\[" v "\\]" {on=1; next} /^## \[/ {on=0} on' "$ROOT/CHANGELOG.md" > "$WORK/notes.md"
[ -s "$WORK/notes.md" ] || { echo "ERROR: no section [$VERSION] in CHANGELOG.md" >&2; exit 1; }
printf '\n---\n**Instalar no Android:** baixe `snackings-%s.apk` e abra no celular (ou `adb install -r snackings-%s.apk`). Assinado com a chave de desenvolvimento: atualiza por cima das versões anteriores.\n' "$VERSION" "$VERSION" >> "$WORK/notes.md"
gh release create "$TAG" "$APK" --verify-tag --title "SnacKings $VERSION" --notes-file "$WORK/notes.md"
gh release view "$TAG" --json url -q .url
