#!/data/data/com.termux/files/usr/bin/bash

echo "=== 1. os_host::load_module (dlopen flags) ==="
tail -n 60 ~/honeydew/vendor/lemon-studio/os-host/src/lib.rs

echo ""
echo "=== 2. os_vst3::module_entry ==="
grep -n -A 25 "fn module_entry" ~/honeydew/vendor/lemon-studio/os-vst3/src/lib.rs

echo ""
echo "=== 3. Where Scanned errors are stored/logged ==="
grep -rnE "scan_counts|Scanned::failed|\.error" ~/honeydew/src/plugins/

echo ""
echo "=== 4. Check RPATH vs RUNPATH on Polymorph.so ==="
readelf -d /storage/emulated/0/VST/Polymorph.vst3/Contents/aarch64-android/Polymorph.so | grep -E "NEEDED|RPATH|RUNPATH"

echo ""
echo "=== 5. Check all files in /storage/emulated/0/VST ==="
ls -la /storage/emulated/0/VST
