@echo off
echo Building MedBill for Windows...
echo.

REM Clean previous build
echo Cleaning previous build...
flutter clean
echo.

REM Get dependencies
echo Getting dependencies...
flutter pub get
echo.

REM Patch Windows plugin files to exclude flutter_secure_storage_windows
echo Patching Windows plugin files...
dart run scripts/patch_windows_plugins.dart
echo.

REM Build for Windows
echo Building Windows application...
flutter build windows --release

echo.
echo Build complete!
pause
