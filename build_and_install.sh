#!/usr/bin/env bash
# build_and_install.sh – Build a debug APK and install it on a connected Android phone

set -e

# Change to project root (ensure this script lives in the root directory)
PROJECT_ROOT="$(dirname "$(realpath "$0")")"
cd "$PROJECT_ROOT"

# Ensure Flutter is in PATH; adjust if you installed elsewhere
# export PATH="$HOME/flutter/bin:$PATH"

# Verify a device is connected
if ! flutter devices | grep -q "android"; then
  echo "No Android device detected. Connect your phone via USB and enable USB debugging."
  exit 1
fi

# Build a debug APK (fast, no signing key needed)
echo "Building debug APK..."
flutter build apk --debug

APK_PATH="${PROJECT_ROOT}/build/app/outputs/flutter-apk/app-debug.apk"

if [ ! -f "$APK_PATH" ]; then
  echo "APK not found at $APK_PATH"
  exit 1
fi
# Install the APK on the device
echo "Installing APK on connected device..."
adb install -r "$APK_PATH"

echo "✅ Installation complete! Launch the app from your device."
