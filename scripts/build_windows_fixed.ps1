# PowerShell script to build Windows with flutter_secure_storage excluded
Write-Host "Building MedBill for Windows (with flutter_secure_storage fix)..." -ForegroundColor Cyan
Write-Host ""

# Step 1: Clean build
Write-Host "Step 1: Cleaning previous build..." -ForegroundColor Yellow
flutter clean
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Host ""

# Step 2: Get dependencies  
Write-Host "Step 2: Getting dependencies..." -ForegroundColor Yellow
flutter pub get
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Host ""

# Step 3: Generate plugin files by running flutter build in config mode
Write-Host "Step 3: Generating plugin configuration..." -ForegroundColor Yellow
flutter build windows --release --no-pub 2>&1 | Out-Null
# This will fail but will generate the plugin files

# Step 4: Patch the generated files
Write-Host "Step 4: Patching Windows plugin files..." -ForegroundColor Yellow
$cmakeFile = "windows\flutter\generated_plugins.cmake"
$registrantFile = "windows\flutter\generated_plugin_registrant.cc"

if (Test-Path $cmakeFile) {
    $content = Get-Content $cmakeFile -Raw
    $content = $content -replace '  flutter_secure_storage_windows', '  # flutter_secure_storage_windows  # Excluded - requires ATL/MFC'
    Set-Content $cmakeFile $content
    Write-Host "  Patched generated_plugins.cmake" -ForegroundColor Green
}

if (Test-Path $registrantFile) {
    $content = Get-Content $registrantFile -Raw
    $content = $content -replace '#include <flutter_secure_storage_windows/flutter_secure_storage_windows_plugin.h>', '// #include <flutter_secure_storage_windows/flutter_secure_storage_windows_plugin.h>  // Excluded'
    $content = $content -replace '  FlutterSecureStorageWindowsPluginRegisterWithRegistrar\(\s+registry->GetRegistrarForPlugin\("FlutterSecureStorageWindowsPlugin"\)\);', '  // FlutterSecureStorageWindowsPluginRegisterWithRegistrar(`n  //     registry->GetRegistrarForPlugin("FlutterSecureStorageWindowsPlugin"));  // Excluded'
    Set-Content $registrantFile $content
    Write-Host "  Patched generated_plugin_registrant.cc" -ForegroundColor Green
}
Write-Host ""

# Step 5: Build Windows application
Write-Host "Step 5: Building Windows application..." -ForegroundColor Yellow
flutter build windows --release --no-pub
if ($LASTEXITCODE -ne 0) {
    Write-Host "Build failed!" -ForegroundColor Red
    exit $LASTEXITCODE
}

Write-Host ""
Write-Host "Build completed successfully!" -ForegroundColor Green
Write-Host "Executable location: build\windows\x64\runner\Release\medbill.exe" -ForegroundColor Cyan
