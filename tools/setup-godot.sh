#!/usr/bin/env bash
# Installs the pinned Godot editor (and optionally the Android export templates) without sudo, verifying SHA-512.
# Used by CI and by developers. Editor ~78 MB; templates ~1.3 GB download (only Android files are kept).
# --jdk installs Temurin JDK 17 in ~/Ferramentas/jdk-17 (Godot needs a full JDK to sign APKs) and points the
# Godot editor settings at it and at the Android SDK.
# Usage: tools/setup-godot.sh [--templates] [--jdk]
set -euo pipefail
GODOT_VERSION="4.7.2"
BASE="https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}-stable"
DEST="${GODOT_HOME:-$HOME/Ferramentas/Godot}"
BIN_DIR="${BIN_DIR:-$HOME/.local/bin}"
TEMPLATES="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/${GODOT_VERSION}.stable"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
mkdir -p "$DEST" "$BIN_DIR"
curl -fsSL -o "$TMP/SHA512-SUMS.txt" "$BASE/SHA512-SUMS.txt"

verify() {  # verify <downloaded file> <release asset name>
  local sum; sum="$(awk -v n="$2" '$2 == n {print $1}' "$TMP/SHA512-SUMS.txt")"
  [ -n "$sum" ] || { echo "ERROR: no checksum for $2" >&2; exit 1; }
  echo "$sum  $1" | sha512sum -c --quiet
}

EDITOR="$DEST/godot-${GODOT_VERSION}"
if [ ! -x "$EDITOR" ]; then
  asset="Godot_v${GODOT_VERSION}-stable_linux.x86_64.zip"
  curl -fsSL -o "$TMP/$asset" "$BASE/$asset"
  verify "$TMP/$asset" "$asset"
  unzip -q -o "$TMP/$asset" -d "$TMP"
  mv "$TMP/Godot_v${GODOT_VERSION}-stable_linux.x86_64" "$EDITOR"
  chmod +x "$EDITOR"
fi
ln -sf "$EDITOR" "$BIN_DIR/godot"
"$BIN_DIR/godot" --version

if [ "${1:-}" = "--templates" ] && [ ! -f "$TEMPLATES/android_debug.apk" ]; then
  asset="Godot_v${GODOT_VERSION}-stable_export_templates.tpz"
  curl -fsSL -o "$TMP/$asset" "$BASE/$asset"
  verify "$TMP/$asset" "$asset"
  mkdir -p "$TEMPLATES"
  unzip -q -o -j "$TMP/$asset" 'templates/android_*' 'templates/version.txt' -d "$TEMPLATES"
  ls -lh "$TEMPLATES"
fi

if [[ " $* " == *" --jdk "* ]]; then
  JDK="${JDK_HOME_DIR:-$HOME/Ferramentas/jdk-17}"
  if [ ! -x "$JDK/bin/javac" ]; then
    api="https://api.adoptium.net/v3/binary/latest/17/ga/linux/x64/jdk/hotspot/normal/eclipse"
    curl -fsSL -o "$TMP/jdk.tar.gz" "$api"
    curl -fsSL "https://api.adoptium.net/v3/assets/latest/17/hotspot?architecture=x64&image_type=jdk&os=linux&vendor=eclipse" \
      | python3 -c 'import json,sys; print(json.load(sys.stdin)[0]["binary"]["package"]["checksum"])' > "$TMP/jdk.sha256"
    echo "$(cat "$TMP/jdk.sha256")  $TMP/jdk.tar.gz" | sha256sum -c --quiet
    mkdir -p "$JDK" && tar -xzf "$TMP/jdk.tar.gz" -C "$JDK" --strip-components=1
  fi
  "$JDK/bin/javac" -version
  SETTINGS="${XDG_CONFIG_HOME:-$HOME/.config}/godot/editor_settings-${GODOT_VERSION%.*}.tres"
  [ -f "$SETTINGS" ] || "$BIN_DIR/godot" --headless --editor --quit >/dev/null 2>&1 || true
  SDK="${ANDROID_HOME:-$HOME/Android/Sdk}"
  for kv in "export/android/java_sdk_path=$JDK" "export/android/android_sdk_path=$SDK"; do
    key="${kv%%=*}"; val="${kv#*=}"
    if grep -q "^$key = " "$SETTINGS"; then
      sed -i "s|^$key = .*|$key = \"$val\"|" "$SETTINGS"
    else
      echo "$key = \"$val\"" >> "$SETTINGS"
    fi
  done
  grep "^export/android/" "$SETTINGS"
fi
