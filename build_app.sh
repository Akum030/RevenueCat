#!/bin/bash

# Quick Build and Install Script for InvestPulse

echo "🚀 Building InvestPulse..."

# Set paths
export PATH="/c/Program Files/Git/cmd:$PATH"
export ANDROID_HOME="$LOCALAPPDATA/Android/Sdk"
export PUB_CACHE="$LOCALAPPDATA/Pub/Cache"

# Navigate to project
cd "$(dirname "$0")"

# Clean and build
echo "📦 Cleaning previous build..."
../tools/flutter/bin/flutter.bat clean

echo "📥 Getting dependencies..."
../tools/flutter/bin/flutter.bat pub get

echo "🔨 Building release APK..."
../tools/flutter/bin/flutter.bat build apk --release --no-tree-shake-icons

echo ""
echo "✅ Build complete!"
echo "📍 APK Location: build/app/outputs/flutter-apk/app-release.apk"
echo ""
echo "📱 To install on your device:"
echo "1. Enable Wireless Debugging"
echo "2. Run: install_app.bat"
echo "3. Or manually: adb install -r build/app/outputs/flutter-apk/app-release.apk"
echo ""
