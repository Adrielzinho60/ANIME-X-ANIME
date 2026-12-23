#!/usr/bin/env bash
# Gera um APK Universal (ARM32 + ARM64).
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
mkdir -p build
"$GODOT" --headless --path . --import
scene_out=$(timeout 60 "$GODOT" --headless --path . --quit-after 2 2>&1) || { echo "$scene_out"; exit 1; }
echo "$scene_out"
! grep -qE "(SCRIPT ERROR|Parse Error:|Failed to load script)" <<<"$scene_out" || { echo "Erro de parser/execução GDScript detectado"; exit 1; }
out=$(timeout 120 "$GODOT" --headless --path . -s tests/run_tests.gd 2>&1) || { echo "$out"; exit 1; }
echo "$out"
grep -q "TESTES OK" <<<"$out" && ! grep -q "SCRIPT ERROR" <<<"$out"
save_out=$(timeout 120 "$GODOT" --headless --path . -s tests/test_save.gd 2>&1) || { echo "$save_out"; exit 1; }
echo "$save_out"
grep -q "SAVE TESTS OK" <<<"$save_out" && ! grep -q "SCRIPT ERROR" <<<"$save_out"
apk="build/anime-x-anime-universal.apk"
"$GODOT" --headless --path . --export-debug "Android Universal" "$apk"
found=$(unzip -Z1 "$apk" | awk -F/ '$1=="lib"{print $2}' | sort -u | xargs)
expected="arm64-v8a armeabi-v7a"
[ "$found" = "$expected" ] || { echo "ABIs incorretas em $apk: $found"; exit 1; }
apksigner verify "$apk"
echo "ok $apk [$found]"
