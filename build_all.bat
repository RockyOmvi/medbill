@echo off
echo Building MedBill for all platforms...

echo.
echo Building Android...
flutter build apk --release
flutter build appbundle --release

echo.
echo Building Windows...
flutter build windows --release

echo.
echo Building Web...
flutter build web --release --web-renderer canvaskit --pwa-strategy offline-first

echo.
echo Packaging Windows MSIX...
flutter pub run msix:create

echo.
echo All builds completed!
echo.
echo Build outputs can be found in:
echo Android APK: build\app\outputs\flutter-apk\app-release.apk
echo Android Bundle: build\app\outputs\bundle\release\app-release.aab
echo Windows: build\windows\runner\Release
echo Web: build\web
echo Windows MSIX: build\windows\runner\Release\medbill.msix