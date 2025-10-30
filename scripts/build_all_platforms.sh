#!/bin/bash
# MedBill - Multi-Platform Build Script for macOS/Linux
# This script builds the app for all supported platforms

set -e  # Exit on any error

echo "========================================"
echo "MedBill Multi-Platform Build Script"
echo "========================================"

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "ERROR: Flutter is not installed or not in PATH"
    exit 1
fi

# Check if GEMINI_API_KEY is set
if [ -z "$GEMINI_API_KEY" ]; then
    echo "ERROR: GEMINI_API_KEY environment variable is not set"
    echo "Please set your Gemini API key: export GEMINI_API_KEY=your_api_key_here"
    exit 1
fi

echo "Flutter version:"
flutter --version

echo ""
echo "========================================"
echo "Cleaning and preparing project..."
echo "========================================"
flutter clean
flutter pub get
flutter packages pub run build_runner build --delete-conflicting-outputs

echo ""
echo "========================================"
echo "Running tests..."
echo "========================================"
if ! flutter test; then
    echo "WARNING: Some tests failed. Continue anyway? (y/N)"
    read -r continue
    if [[ ! $continue =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

echo ""
echo "========================================"
echo "Building Android APK..."
echo "========================================"
flutter build apk --release --dart-define=GEMINI_API_KEY="$GEMINI_API_KEY"

echo ""
echo "========================================"
echo "Building Android App Bundle..."
echo "========================================"
flutter build appbundle --release --dart-define=GEMINI_API_KEY="$GEMINI_API_KEY"

# Build iOS only on macOS
if [[ "$OSTYPE" == "darwin"* ]]; then
    echo ""
    echo "========================================"
    echo "Building iOS..."
    echo "========================================"
    flutter build ios --release --dart-define=GEMINI_API_KEY="$GEMINI_API_KEY"
    
    echo ""
    echo "========================================"
    echo "Building macOS..."
    echo "========================================"
    flutter build macos --release --dart-define=GEMINI_API_KEY="$GEMINI_API_KEY"
fi

# Build Linux only on Linux
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    echo ""
    echo "========================================"
    echo "Building Linux..."
    echo "========================================"
    flutter build linux --release --dart-define=GEMINI_API_KEY="$GEMINI_API_KEY"
fi

echo ""
echo "========================================"
echo "Building Web..."
echo "========================================"
flutter build web --release --dart-define=GEMINI_API_KEY="$GEMINI_API_KEY"

echo ""
echo "========================================"
echo "Build Summary"
echo "========================================"
echo "Android APK: build/app/outputs/flutter-apk/app-release.apk"
echo "Android Bundle: build/app/outputs/bundle/release/app-release.aab"

if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "iOS: build/ios/iphoneos/Runner.app"
    echo "macOS: build/macos/Build/Products/Release/MedBill.app"
fi

if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    echo "Linux: build/linux/x64/release/bundle/"
fi

echo "Web: build/web/"

echo ""
echo "========================================"
echo "All builds completed successfully!"
echo "========================================"
