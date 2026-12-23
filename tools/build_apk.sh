#!/usr/bin/env bash
# Gera os 3 APKs de teste. Requer: godot 4.7.2 ($GODOT), export templates,
# Android SDK configurado nas preferências do editor e keystore de debug.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
mkdir -p build
"$GODOT" --headless --path . --import
out=$(timeout 120 "$GODOT" --headless --path . -s tests/run_tests.gd 2>&1) || { echo "$out"; exit 1; }
echo "$out"
grep -q "TESTES OK" <<<"$out" && ! grep -q "SCRIPT ERROR" <<<"$out"
for preset in "Android Universal:universal:armeabi-v7a arm64-v8a" "Android ARM32:arm32:armeabi-v7a" "Android ARM64:arm64:arm64-v8a"; do
  IFS=: read -r name suffix abis <<<"$preset"
  apk="build/anime-x-anime-$suffix.apk"
  "$GODOT" --headless --path . --export-debug "$name" "$apk"
  found=$(unzip -Z1 "$apk" | awk -F/ '$1=="lib"{print $2}' | sort -u | xargs)
  [ "$found" = "$(tr ' ' '\n' <<<"$abis" | sort | xargs)" ] || { echo "ABI errada em $apk: $found"; exit 1; }
  apksigner verify "$apk"
  echo "ok $apk [$found]"
done
