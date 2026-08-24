#!/bin/bash

# ==============================================================================
# FLOW Ride-Hailing Application - Automated Build & Test Script
# ==============================================================================
# This script executes tests, builds the production Android APK, and copies
# the output directly to your macOS Desktop.
# ==============================================================================

set -e # Exit immediately if a command exits with a non-zero status

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

DESKTOP_DIR="$HOME/Desktop"
APK_SOURCE="build/app/outputs/flutter-apk/app-release.apk"
TARGET_NAME="flow_app_release.apk"
TARGET_PATH="$DESKTOP_DIR/$TARGET_NAME"

# Colors for terminal output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "\n${BLUE}=====================================================${NC}"
echo -e "${BLUE}        🚀  FLOW APP - BUILD & EXPORT SCRIPT        ${NC}"
echo -e "${BLUE}=====================================================${NC}\n"

# 1. Check Flutter Installation
echo -e "${YELLOW}[1/5] Checking Flutter SDK environment...${NC}"
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}Error: Flutter is not installed or not in your PATH.${NC}"
    exit 1
fi
flutter --version | head -n 1
echo -e "${GREEN}✓ Flutter SDK is ready.${NC}\n"

# 2. Get Dependencies
echo -e "${YELLOW}[2/5] Fetching package dependencies...${NC}"
flutter pub get
echo -e "${GREEN}✓ Dependencies resolved.${NC}\n"

# 3. Run Static Analysis & Tests
echo -e "${YELLOW}[3/5] Running static analysis & automated tests...${NC}"
flutter analyze
flutter test
echo -e "${GREEN}✓ All tests and code analysis passed successfully!${NC}\n"

# 4. Build Release Android APK
echo -e "${YELLOW}[4/5] Building Android Release APK (this may take a few minutes)...${NC}"
flutter build apk --release

# 5. Verify & Copy to Desktop
echo -e "\n${YELLOW}[5/5] Exporting APK to Desktop...${NC}"
if [ -f "$APK_SOURCE" ]; then
    cp "$APK_SOURCE" "$TARGET_PATH"
    # Also create standard alias
    cp "$APK_SOURCE" "$DESKTOP_DIR/flow_app.apk"
    
    APK_SIZE=$(du -h "$TARGET_PATH" | cut -f1)
    
    echo -e "${GREEN}=====================================================${NC}"
    echo -e "${GREEN}  ✓ BUILD SUCCESSFUL!${NC}"
    echo -e "${GREEN}=====================================================${NC}"
    echo -e "  📦 File:      ${TARGET_NAME}"
    echo -e "  📍 Location:  ${TARGET_PATH}"
    echo -e "  📊 Size:      ${APK_SIZE}"
    echo -e "${GREEN}=====================================================${NC}"
    
    # Check for connected ADB device
    ADB_BIN="/opt/homebrew/share/android-commandlinetools/platform-tools/adb"
    if [ -f "$ADB_BIN" ]; then
        echo -e "\n${BLUE}📲 Connected Android Device Detected:${NC}"
        "$ADB_BIN" devices | grep "device$" || true
        echo -e "To install directly to your connected device, run:"
        echo -e "${YELLOW}  $ADB_BIN install -r $TARGET_PATH${NC}\n"
    fi
else
    echo -e "${RED}Error: Output APK not found at $APK_SOURCE${NC}"
    exit 1
fi
