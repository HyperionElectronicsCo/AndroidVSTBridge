#!/data/data/com.termux/files/usr/bin/bash

OUT_BUNDLE="/storage/emulated/0/Download/Polymorph-Android-Standalone/Polymorph.vst3"
BIN_DIR="$OUT_BUNDLE/Contents/aarch64-linux"

echo "=== 1. Creating Self-Contained VST3 Bundle ==="
mkdir -p "$OUT_BUNDLE"
cp -r /data/data/com.termux/files/home/Polymorph.vst3/* "$OUT_BUNDLE/"

echo "=== 2. Bundling Shim & Termux Shared Libraries Inside Contents/aarch64-linux ==="
cp /data/data/com.termux/files/home/glibc_shim/libglibc_shim.so "$BIN_DIR/"
cp /data/data/com.termux/files/usr/lib/libfreetype.so "$BIN_DIR/"
cp /data/data/com.termux/files/usr/lib/libfontconfig.so "$BIN_DIR/"
cp /data/data/com.termux/files/usr/lib/libasound.so "$BIN_DIR/"
# Include transitive deps of freetype/fontconfig if present
cp /data/data/com.termux/files/usr/lib/libexpat.so* "$BIN_DIR/" 2>/dev/null || true
cp /data/data/com.termux/files/usr/lib/libpng16.so* "$BIN_DIR/" 2>/dev/null || true
cp /data/data/com.termux/files/usr/lib/libbz2.so* "$BIN_DIR/" 2>/dev/null || true
cp /data/data/com.termux/files/usr/lib/libbrotlidec.so* "$BIN_DIR/" 2>/dev/null || true
cp /data/data/com.termux/files/usr/lib/libbrotlicommon.so* "$BIN_DIR/" 2>/dev/null || true

echo "=== 3. Setting RPATH to \$ORIGIN on All Bundled Libraries ==="
for so in "$BIN_DIR"/*.so*; do
    patchelf --set-rpath '$ORIGIN' "$so" 2>/dev/null || true
done

echo "=== Done! Self-contained bundle saved to: ==="
echo "$OUT_BUNDLE"
ls -lh "$BIN_DIR"
