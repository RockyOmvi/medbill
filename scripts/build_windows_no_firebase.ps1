# PowerShell script to build Windows WITHOUT Firebase (workaround for linker issues)
Write-Host "Building MedBill for Windows (Firebase disabled)..." -ForegroundColor Cyan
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

# Step 3: Temporarily disable Firebase plugins in generated_plugins.cmake
Write-Host "Step 3: Configuring plugins (disabling Firebase)..." -ForegroundColor Yellow
flutter build windows --release --no-pub 2>&1 | Out-Null

# Step 4: Patch the generated files
Write-Host "Step 4: Patching plugin files..." -ForegroundColor Yellow
$cmakeFile = "windows\flutter\generated_plugins.cmake"
$registrantFile = "windows\flutter\generated_plugin_registrant.cc"

if (Test-Path $cmakeFile) {
    $content = Get-Content $cmakeFile -Raw
    # Disable Firebase plugins
    $content = $content -replace '  cloud_firestore', '  # cloud_firestore  # Disabled - Firebase linker issues'
    $content = $content -replace '  firebase_auth', '  # firebase_auth  # Disabled - Firebase linker issues'
    $content = $content -replace '  firebase_core', '  # firebase_core  # Disabled - Firebase linker issues'
    $content = $content -replace '  firebase_storage', '  # firebase_storage  # Disabled - Firebase linker issues'
    # Disable flutter_secure_storage
    $content = $content -replace '  flutter_secure_storage_windows', '  # flutter_secure_storage_windows  # Disabled - requires ATL/MFC'
    Set-Content $cmakeFile $content
    Write-Host "  Patched generated_plugins.cmake" -ForegroundColor Green
}

if (Test-Path $registrantFile) {
    $lines = Get-Content $registrantFile
    $newLines = @()
    
    foreach ($line in $lines) {
        if ($line -match 'cloud_firestore|firebase_auth|firebase_core|firebase_storage|flutter_secure_storage_windows') {
            if ($line -match '#include' -or $line -match 'RegisterWithRegistrar') {
                $newLines += "// $line  // Disabled - Firebase/SecureStorage"
            } else {
                $newLines += $line
            }
        } else {
            $newLines += $line
        }
    }
    
    $newLines | Set-Content $registrantFile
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
Write-Host ""
Write-Host "NOTE: This build has Firebase disabled. Use mock services for testing." -ForegroundColor Yellow
