#!/usr/bin/env bash
# Usage: download.sh <url> <dest_path>
set -euo pipefail

URL="${1:?Usage: download.sh <url> <dest_path>}"
DEST="${2:?Usage: download.sh <url> <dest_path>}"

if [ -f "$DEST" ]; then
    echo "[SKIP] $(basename "$DEST") already exists"
    exit 0
fi

echo "[DL] $(basename "$DEST")"
wget -q --show-progress "$URL" -O "$DEST"