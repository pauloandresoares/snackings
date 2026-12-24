#!/usr/bin/env bash
# Read-only inventory of the toolchain. Does not install or modify anything.
set -u
printf '== Tools ==\n'
for tool in git git-lfs godot blender java keytool adb gh python3; do
  if command -v "$tool" >/dev/null; then printf '%s: %s\n' "$tool" "$(command -v "$tool")"; else printf '%s: NOT FOUND\n' "$tool"; fi
done
command -v godot >/dev/null && godot --version
printf '\n== Godot / Android ==\n'
ls -d "${XDG_DATA_HOME:-$HOME/.local/share}"/godot/export_templates/*/ 2>/dev/null || echo "export templates: NOT FOUND"
ls "${ANDROID_HOME:-$HOME/Android/Sdk}/build-tools" 2>/dev/null | tr '\n' ' '; echo
[ -x "$HOME/Ferramentas/jdk-17/bin/javac" ] && "$HOME/Ferramentas/jdk-17/bin/javac" -version || echo "JDK 17: NOT FOUND"
[ -f "$HOME/.android/snackings-debug.keystore" ] && echo "debug keystore: ok" || echo "debug keystore: NOT FOUND (docs/ENVIRONMENT.md)"
command -v adb >/dev/null && adb devices | tail -n +2
