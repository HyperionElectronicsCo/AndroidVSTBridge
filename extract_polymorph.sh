#!/data/data/com.termux/files/usr/bin/bash

EXE_FILE="/storage/emulated/0/Download/Polymorph-1.0.4-win-arm64.exe"
OUT_DIR="/storage/emulated/0/Download/Extracted"

echo "=== 1. Checking Storage Permissions ==="
if [ ! -r "/storage/emulated/0/Download" ]; then
    echo "Storage permission missing. Requesting access..."
    termux-setup-storage
    echo "Please tap 'Allow' on the Android popup, then run: bash extract_polymorph.sh"
    exit 1
fi

echo "=== 2. Checking Dependencies (p7zip) ==="
if ! command -v 7z &> /dev/null; then
    echo "Installing p7zip..."
    pkg update -y && pkg install p7zip -y
fi

echo "=== 3. Verifying Target File ==="
if [ ! -f "$EXE_FILE" ]; then
    echo "ERROR: File not found at $EXE_FILE"
    exit 1
fi

echo "=== 4. Extracting Outer Installer ==="
mkdir -p "$OUT_DIR"
7z x "$EXE_FILE" -o"$OUT_DIR" -y

echo "=== 5. Extracting Inner App Archive (if present) ==="
if ls "$OUT_DIR/\$PLUGINSDIR/"*.7z 1> /dev/null 2>&1; then
    mkdir -p "$OUT_DIR/App"
    7z x "$OUT_DIR/\$PLUGINSDIR/"*.7z -o"$OUT_DIR/App" -y
    echo "Inner archive unpacked into: $OUT_DIR/App"
fi

echo "=== Done! Files extracted to: $OUT_DIR ==="
ls -la "$OUT_DIR"
