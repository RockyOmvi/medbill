@echo off
REM MedBill - Multi-Platform Build Script for Windows
REM This script builds the app for all supported platforms

echo ========================================
echo MedBill Multi-Platform Build Script
echo ========================================

REM Check if Flutter is installed
flutter --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Flutter is not installed or not in PATH
    pause
    exit /b 1
)

REM Check if GEMINI_API_KEY is set
if "%GEMINI_API_KEY%"=="" (
    echo ERROR: GEMINI_API_KEY environment variable is not set
    echo Please set your Gemini API key: set GEMINI_API_KEY=your_api_key_here
    pause
    exit /b 1
)

echo Flutter version:
flutter --version

echo.
echo ========================================
echo Cleaning and preparing project...
echo ========================================
flutter clean
flutter pub get
flutter packages pub run build_runner build --delete-conflicting-outputs

echo.
echo ========================================
echo Running tests...
echo ========================================
flutter test
if %errorlevel% neq 0 (
    echo WARNING: Some tests failed. Continue anyway? (Y/N)
    set /p continue=
    if /i not "%continue%"=="Y" exit /b 1
)

echo.
echo ========================================
echo Building Android APK...
echo ========================================
flutter build apk --release --dart-define=GEMINI_API_KEY=%GEMINI_API_KEY%
if %errorlevel% neq 0 (
    echo ERROR: Android APK build failed
    pause
    exit /b 1
)

echo.
echo ========================================
echo Building Android App Bundle...
echo ========================================
flutter build appbundle --release --dart-define=GEMINI_API_KEY=%GEMINI_API_KEY%
if %errorlevel% neq 0 (
    echo ERROR: Android App Bundle build failed
    pause
    exit /b 1
)

echo.
echo ========================================
echo Building Windows...
echo ========================================
flutter build windows --release --dart-define=GEMINI_API_KEY=%GEMINI_API_KEY%
if %errorlevel% neq 0 (
    echo ERROR: Windows build failed
    pause
    exit /b 1
)

echo.
echo ========================================
echo Building Web...
echo ========================================
flutter build web --release --dart-define=GEMINI_API_KEY=%GEMINI_API_KEY%
if %errorlevel% neq 0 (
    echo ERROR: Web build failed
    pause
    exit /b 1
)

echo.
echo ========================================
echo Build Summary
echo ========================================
echo Android APK: build\app\outputs\flutter-apk\app-release.apk
echo Android Bundle: build\app\outputs\bundle\release\app-release.aab
echo Windows: build\windows\runner\Release\
echo Web: build\web\

echo.
echo ========================================
echo All builds completed successfully!
echo ========================================
pause
