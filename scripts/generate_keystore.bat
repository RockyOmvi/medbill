@echo off
REM MedBill - Android Keystore Generation Script
REM This script generates a keystore for signing Android releases

echo ========================================
echo MedBill Android Keystore Generator
echo ========================================

REM Check if keytool is available
keytool -help >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: keytool is not found. Please ensure Java JDK is installed and in PATH
    pause
    exit /b 1
)

echo Generating Android keystore for MedBill...
echo.
echo Please provide the following information:
echo.

REM Generate keystore
keytool -genkey -v -keystore android\app\upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

if %errorlevel% equ 0 (
    echo.
    echo ========================================
    echo Keystore generated successfully!
    echo ========================================
    echo.
    echo Location: android\app\upload-keystore.jks
    echo.
    echo Next steps:
    echo 1. Copy android\key.properties.example to android\key.properties
    echo 2. Edit android\key.properties with your keystore details:
    echo    storePassword=your_store_password
    echo    keyPassword=your_key_password
    echo    keyAlias=upload
    echo    storeFile=upload-keystore.jks
    echo.
    echo IMPORTANT: Keep your keystore and passwords secure!
    echo Do not commit key.properties to version control.
) else (
    echo ERROR: Failed to generate keystore
)

pause
