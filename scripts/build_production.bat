@echo off
REM MedBill - Production Build Script
REM This script builds the app for production with proper API keys

echo ========================================
echo MedBill Production Build Script
echo ========================================

REM Load environment variables from .env file
if exist .env (
    echo Loading environment variables from .env file...
    for /f "usebackq tokens=1,2 delims==" %%a in (".env") do (
        if not "%%a"=="" if not "%%a:~0,1%"=="#" (
            set "%%a=%%b"
        )
    )
) else (
    echo ERROR: .env file not found. Please copy .env.example to .env and configure your API keys.
    pause
    exit /b 1
)

REM Check if GEMINI_API_KEY is set
if "%GEMINI_API_KEY%"=="" (
    echo ERROR: GEMINI_API_KEY is not set in .env file
    pause
    exit /b 1
)

echo Using API Key: %GEMINI_API_KEY:~0,10%...
echo Using Firebase Project: %FIREBASE_PROJECT_ID%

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
echo Building Android App Bundle (Production)...
echo ========================================
flutter build appbundle --release ^
    --dart-define=GEMINI_API_KEY=%GEMINI_API_KEY% ^
    --dart-define=FIREBASE_PROJECT_ID=%FIREBASE_PROJECT_ID% ^
    --dart-define=FIREBASE_API_KEY=%FIREBASE_API_KEY% ^
    --dart-define=FIREBASE_APP_ID=%FIREBASE_APP_ID% ^
    --dart-define=STORAGE_BUCKET=%STORAGE_BUCKET% ^
    --dart-define=ENVIRONMENT=%ENVIRONMENT% ^
    --obfuscate --split-debug-info=build/debug-info/

if %errorlevel% neq 0 (
    echo ERROR: Android App Bundle build failed
    pause
    exit /b 1
)

echo.
echo ========================================
echo Building Windows (Production)...
echo ========================================
flutter build windows --release ^
    --dart-define=GEMINI_API_KEY=%GEMINI_API_KEY% ^
    --dart-define=FIREBASE_PROJECT_ID=%FIREBASE_PROJECT_ID% ^
    --dart-define=FIREBASE_API_KEY=%FIREBASE_API_KEY% ^
    --dart-define=FIREBASE_APP_ID=%FIREBASE_APP_ID% ^
    --dart-define=STORAGE_BUCKET=%STORAGE_BUCKET% ^
    --dart-define=ENVIRONMENT=%ENVIRONMENT%

if %errorlevel% neq 0 (
    echo ERROR: Windows build failed
    pause
    exit /b 1
)

echo.
echo ========================================
echo Building Web (Production)...
echo ========================================
flutter build web --release ^
    --dart-define=GEMINI_API_KEY=%GEMINI_API_KEY% ^
    --dart-define=FIREBASE_PROJECT_ID=%FIREBASE_PROJECT_ID% ^
    --dart-define=FIREBASE_API_KEY=%FIREBASE_API_KEY% ^
    --dart-define=FIREBASE_APP_ID=%FIREBASE_APP_ID% ^
    --dart-define=STORAGE_BUCKET=%STORAGE_BUCKET% ^
    --dart-define=ENVIRONMENT=%ENVIRONMENT%

if %errorlevel% neq 0 (
    echo ERROR: Web build failed
    pause
    exit /b 1
)

echo.
echo ========================================
echo Production Build Summary
echo ========================================
echo Android App Bundle: build\app\outputs\bundle\release\app-release.aab
echo Windows: build\windows\runner\Release\
echo Web: build\web\

echo.
echo ========================================
echo All production builds completed successfully!
echo ========================================
echo.
echo Next steps:
echo 1. Test the builds on target devices
echo 2. Upload Android App Bundle to Google Play Console
echo 3. Deploy web build to your hosting provider
echo 4. Distribute Windows build to users

pause
