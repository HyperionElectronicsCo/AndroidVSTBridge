#!/data/data/com.termux/files/usr/bin/bash

SRC_VST3="/storage/emulated/0/Download/Polymorph-1.0.4-linux-aarch64/Polymorph-1.0.4-linux-aarch64/Polymorph.vst3"
DST_DIR="/storage/emulated/0/Download/Polymorph-Android"
DST_SO="$DST_DIR/Polymorph.vst3/Contents/aarch64-linux/Polymorph.so"

echo "=== 1. Installing Termux Font & Audio Stub Libraries ==="
pkg install patchelf freetype fontconfig alsa-lib -y

echo "=== 2. Copying VST3 Bundle ==="
mkdir -p "$DST_DIR"
cp -r "$SRC_VST3" "$DST_DIR/"

echo "=== 3. Patching glibc References to Android Bionic ==="
patchelf --replace-needed libc.so.6 libc.so "$DST_SO"
patchelf --replace-needed libm.so.6 libm.so "$DST_SO"
patchelf --replace-needed libdl.so.2 libdl.so "$DST_SO"
patchelf --replace-needed libpthread.so.0 libc.so "$DST_SO"
patchelf --replace-needed librt.so.1 libc.so "$DST_SO"

echo "=== 4. Patching Font & ALSA Libraries to Termux Paths ==="
patchelf --replace-needed libfreetype.so.6 libfreetype.so "$DST_SO"
patchelf --replace-needed libfontconfig.so.1 libfontconfig.so "$DST_SO"
patchelf --replace-needed libasound.so.2 libasound.so "$DST_SO"

echo "=== 5. Setting RPATH to Termux Libs ==="
patchelf --set-rpath "/data/data/com.termux/files/usr/lib:/system/lib64" "$DST_SO"

echo "=== Verifying Patched Dependencies ==="
readelf -d "$DST_SO" | grep NEEDED

echo "=== Done! Patched VST3 saved at: $DST_DIR/Polymorph.vst3 ==="
