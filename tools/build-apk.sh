#!/usr/bin/env bash
# Exports the Android debug APK (preset "Android", no Gradle) to builds/snackings-<version>.apk, signed with this
# project's developer debug key (~/.android/snackings-debug.keystore unless SNK_DEBUG_KEYSTORE is set), so builds
# install over each other. Create the key once with the keytool command in docs/ENVIRONMENT.md.
# Requires the Godot export templates of the pinned version, JDK 17 and the Android SDK (docs/ENVIRONMENT.md).
# Usage: tools/build-apk.sh [--install]
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-godot}"
GODOT_VERSION="$("$GODOT" --version | cut -d. -f1-4)"
TEMPLATES="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/$GODOT_VERSION"
[ -f "$TEMPLATES/android_debug.apk" ] || {
  echo "ERROR: export templates missing in $TEMPLATES (tools/setup-godot.sh --templates)" >&2; exit 1; }
export JAVA_HOME="${JAVA_HOME:-$HOME/Ferramentas/jdk-17}"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
export GODOT_ANDROID_KEYSTORE_DEBUG_PATH="${SNK_DEBUG_KEYSTORE:-$HOME/.android/snackings-debug.keystore}"
export GODOT_ANDROID_KEYSTORE_DEBUG_USER="${GODOT_ANDROID_KEYSTORE_DEBUG_USER:-androiddebugkey}"
export GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD="${GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD:-android}"
[ -f "$GODOT_ANDROID_KEYSTORE_DEBUG_PATH" ] || {
  echo "ERROR: debug keystore missing: $GODOT_ANDROID_KEYSTORE_DEBUG_PATH (docs/ENVIRONMENT.md)" >&2; exit 1; }

VERSION="$(sed -n 's/^version\/name="\(.*\)"/\1/p' "$ROOT/game/export_presets.cfg" | head -1)"
APK="$ROOT/builds/snackings-$VERSION.apk"
mkdir -p "$ROOT/builds"
rm -f "$APK"
"$GODOT" --headless --path "$ROOT/game" --import >/dev/null 2>&1 || true
"$GODOT" --headless --path "$ROOT/game" --export-debug "Android" "$APK" 2>&1 | grep -E "ERROR|error" | tail -20 || true
[ -s "$APK" ] || { echo "ERROR: export failed, no APK" >&2; exit 1; }
ls -lh "$APK"
if [[ " $* " == *" --install "* ]]; then adb install -r "$APK"; fi
