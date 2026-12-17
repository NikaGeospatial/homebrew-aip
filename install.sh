#!/bin/sh
# Install the latest aip release for macOS or Linux (no Homebrew needed).
#   curl -fsSL https://raw.githubusercontent.com/NikaGeospatial/homebrew-aip/main/install.sh | sh
# Optional: AIP_VERSION=v0.1.0 to pin a release, AIP_INSTALL_DIR to change the folder.
set -eu
REPO=NikaGeospatial/homebrew-aip
DEST=${AIP_INSTALL_DIR:-$HOME/.local/bin}

case "$(uname -s)" in
  Darwin) os=darwin ;;
  Linux) os=linux ;;
  *) echo "aip install: unsupported OS $(uname -s)" >&2; exit 1 ;;
esac
case "$(uname -m)" in
  arm64|aarch64) arch=arm64 ;;
  x86_64|amd64) arch=amd64 ;;
  *) echo "aip install: unsupported CPU $(uname -m)" >&2; exit 1 ;;
esac
command -v curl >/dev/null 2>&1 || { echo "aip install: needs curl" >&2; exit 1; }

if [ -n "${AIP_VERSION:-}" ]; then
  base="https://github.com/$REPO/releases/download/$AIP_VERSION"
else
  base="https://github.com/$REPO/releases/latest/download"
fi

tmp=$(mktemp -d "${TMPDIR:-/tmp}/aip-install.XXXXXX")
cleanup() { rm -f "$tmp"/aip_* "$tmp"/checksums.txt; rmdir "$tmp" 2>/dev/null || true; }
trap cleanup EXIT

asset="aip_${os}_${arch}"
curl -fsSL -o "$tmp/$asset" "$base/$asset"
curl -fsSL -o "$tmp/checksums.txt" "$base/checksums.txt"
expected=$(grep " $asset\$" "$tmp/checksums.txt" | cut -d' ' -f1)
if command -v sha256sum >/dev/null 2>&1; then
  actual=$(sha256sum "$tmp/$asset" | cut -d' ' -f1)
else
  actual=$(shasum -a 256 "$tmp/$asset" | cut -d' ' -f1)
fi
if [ -z "$expected" ] || [ "$expected" != "$actual" ]; then
  echo "aip install: checksum mismatch" >&2
  exit 1
fi

mkdir -p "$DEST"
install -m 0755 "$tmp/$asset" "$DEST/aip"
echo "Installed $("$DEST/aip" version) to $DEST/aip"
case ":$PATH:" in
  *":$DEST:"*) ;;
  *) echo "Add $DEST to your PATH." ;;
esac
