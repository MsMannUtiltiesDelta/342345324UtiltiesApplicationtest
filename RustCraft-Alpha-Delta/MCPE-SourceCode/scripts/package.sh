#!/usr/bin/env bash
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
RP_DIR="$ROOT_DIR/rust-port"
DATA_DIR="$ROOT_DIR/data"
DIST_DIR="$ROOT_DIR/dist"
INSTALLER_DIR="$ROOT_DIR/installer"

if [ ! -d "$RP_DIR" ]; then
  echo -e "${RED}Error: Couldn't find $RP_DIR${NC}" >&2
  exit 1
fi

TARGET=${1:-}
if [ -z "$TARGET" ]; then
  UNAME=$(uname -s)
  case "$UNAME" in
    Linux*) TARGET=linux ;;
    Darwin*) TARGET=macos ;;
    MINGW*|MSYS*|CYGWIN*) TARGET=windows ;;
    *) TARGET=linux ;;
  esac
fi

echo -e "${GREEN}Building RustCraft for $TARGET...${NC}"

cd "$RP_DIR"
cargo build --release

mkdir -p "$DIST_DIR"

case "$TARGET" in
  linux)
    PKG="$DIST_DIR/rustcraft-linux-x86_64"
    rm -rf "$PKG"
    mkdir -p "$PKG"
    cp target/release/rustcraft "$PKG/"
    cp -r "$DATA_DIR" "$PKG/data"
    tar -C "$DIST_DIR" -czf "$DIST_DIR/rustcraft-linux-x86_64.tar.gz" "$(basename "$PKG")"
    echo -e "${GREEN}✓ Packaged: $DIST_DIR/rustcraft-linux-x86_64.tar.gz${NC}"
    echo -e "${YELLOW}To install: tar -xzf rustcraft-linux-x86_64.tar.gz && ./rustcraft/rustcraft${NC}"
    ;;
  macos)
    PKG="$DIST_DIR/rustcraft-macos"
    rm -rf "$PKG"
    mkdir -p "$PKG"
    cp target/release/rustcraft "$PKG/"
    cp -r "$DATA_DIR" "$PKG/data"
    
    # Create DMG if hdiutil is available
    if command -v hdiutil >/dev/null 2>&1; then
      DMG="$DIST_DIR/rustcraft-macos-x86_64.dmg"
      rm -f "$DMG"
      hdiutil create -volname "RustCraft" -srcfolder "$PKG" -ov -format UDZO "$DMG"
      echo -e "${GREEN}✓ Packaged DMG: $DMG${NC}"
    else
      echo -e "${YELLOW}⚠ hdiutil not found, skipping DMG creation${NC}"
    fi
    
    # Always create ZIP as fallback
    ZIP="$DIST_DIR/rustcraft-macos-x86_64.zip"
    rm -f "$ZIP"
    (cd "$DIST_DIR" && zip -q -r "$(basename "$ZIP")" "$(basename "$PKG")")
    echo -e "${GREEN}✓ Packaged ZIP: $ZIP${NC}"
    echo -e "${YELLOW}To install: unzip rustcraft-macos-x86_64.zip && ./rustcraft-macos/rustcraft${NC}"
    ;;
  windows)
    PKG="$DIST_DIR/rustcraft-windows-x86_64"
    rm -rf "$PKG"
    mkdir -p "$PKG"
    
    # Copy binary (either EXE or fallback)
    if [ -f "target/release/rustcraft.exe" ]; then
      cp "target/release/rustcraft.exe" "$PKG/"
    else
      cp "target/release/rustcraft" "$PKG/"
    fi
    
    cp -r "$DATA_DIR" "$PKG/data"
    
    # Create ZIP package
    ZIP="$DIST_DIR/rustcraft-windows-x86_64.zip"
    rm -f "$ZIP"
    (cd "$DIST_DIR" && zip -q -r "$(basename "$ZIP")" "$(basename "$PKG")")
    echo -e "${GREEN}✓ Packaged ZIP: $ZIP${NC}"
    
    # Try to create NSIS installer if available
    if command -v makensis >/dev/null 2>&1 && [ -f "$INSTALLER_DIR/rustcraft.nsi" ]; then
      INSTALLER="$DIST_DIR/rustcraft-windows-x86_64-installer.exe"
      cd "$INSTALLER_DIR"
      makensis -DOUTFILE="$INSTALLER" rustcraft.nsi
      echo -e "${GREEN}✓ Created installer: $INSTALLER${NC}"
      cd "$ROOT_DIR"
    else
      if [ ! -f "$INSTALLER_DIR/rustcraft.nsi" ]; then
        echo -e "${YELLOW}⚠ NSIS script not found, skipping installer creation${NC}"
      else
        echo -e "${YELLOW}⚠ makensis not found, skipping installer creation${NC}"
        echo -e "${YELLOW}   To create an installer, install NSIS: https://nsis.sourceforge.io/${NC}"
      fi
    fi
    echo -e "${YELLOW}To install: unzip rustcraft-windows-x86_64.zip && ./rustcraft-windows-x86_64/rustcraft.exe${NC}"
    ;;
  *)
    echo -e "${RED}Unknown target: $TARGET${NC}" >&2
    exit 1
    ;;
esac

echo ""
echo -e "${GREEN}Build artifacts in: $DIST_DIR${NC}"
ls -lh "$DIST_DIR" | grep rustcraft || true

