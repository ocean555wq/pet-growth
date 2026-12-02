$ErrorActionPreference = 'Stop'

$project = Split-Path -Parent $PSScriptRoot
$runtime = if ($env:PET_GROWTH_ANDROID_RUNTIME) {
    $env:PET_GROWTH_ANDROID_RUNTIME
} else {
    Join-Path $project 'android-runtime'
}
$avdName = 'PetGrowth_Live33'
$device = 'emulator-5554'
$apiBase = 'http://127.0.0.1:18082'
$apk = Join-Path $project 'demo/pet-growth-debug.apk'

function Wait-Until([scriptblock]$Ready, [int]$Seconds, [string]$Failure) {
    $deadline = (Get-Date).AddSeconds($Seconds)
    do {
        if (& $Ready) { return }
        Start-Sleep -Seconds 2
    } while ((Get-Date) -lt $deadline)
    throw $Failure
}

function Get-ProjectEmulator {
    Get-CimInstance Win32_Process -Filter "Name='emulator.exe' OR Name='qemu-system-x86_64.exe' OR Name='qemu-system-x86_64-headless.exe'" |
        Where-Object { $_.CommandLine -match '(?i)(?:^|\s)-avd\s+"?PetGrowth_Live33(?="|\s|$)' }
}

function Test-Backend {
    try { (Invoke-RestMethod -Uri "$apiBase/actuator/health" -TimeoutSec 2).status -eq 'UP' }
    catch { $false }
}

function Get-ApkHash([string]$Path) {
    $stream = [IO.File]::OpenRead($Path)
    $sha256 = [Security.Cryptography.SHA256]::Create()
    try { [BitConverter]::ToString($sha256.ComputeHash($stream)).Replace('-', '') }
    finally {
        $sha256.Dispose()
        $stream.Dispose()
    }
}

if (-not (Test-Path -LiteralPath (Join-Path $runtime 'android-state/avd/PetGrowth_Live33.ini'))) {
    throw "The local Android test environment was not found at $runtime."
}
if (-not (Test-Path -LiteralPath $apk -PathType Leaf)) { throw "The demo APK was not found at $apk." }

if (-not (Test-Path -LiteralPath 'Q:\')) {
    subst.exe Q: $runtime
    if ($LASTEXITCODE -ne 0) { throw 'Could not map the local Android environment to Q:.' }
}
$marker = '.pet-growth-runtime'
$localMarker = Join-Path $runtime $marker
$mappedMarker = Join-Path 'Q:\' $marker
if (-not (Test-Path -LiteralPath $mappedMarker) -or
    (Get-Content -LiteralPath $mappedMarker -Raw) -ne (Get-Content -LiteralPath $localMarker -Raw)) {
    throw 'Drive Q: is already mapped to another directory.'
}

$env:ANDROID_HOME = 'Q:\android-sdk'
$env:ANDROID_USER_HOME = 'Q:\android-state'
$env:ANDROID_AVD_HOME = 'Q:\android-state\avd'
$env:QT_OPENGL = 'software'
$adb = 'Q:\android-sdk\platform-tools\adb.exe'
$emulator = 'Q:\android-sdk\emulator\emulator.exe'

if (-not (Test-Backend)) {
    Write-Host 'Starting the Pet Growth backend on port 18082...'
    $logs = Join-Path $project 'data/startup'
    New-Item -ItemType Directory -Path $logs -Force | Out-Null
    $demo = Join-Path $PSScriptRoot 'run-demo.ps1'
    $backend = Start-Process powershell.exe -ArgumentList @('-NoLogo','-NoProfile','-ExecutionPolicy','Bypass',('-File "' + $demo + '"'),'-ApiPort','18082','-DbPort','13318') `
        -WorkingDirectory $project -PassThru -WindowStyle Hidden `
        -RedirectStandardOutput (Join-Path $logs 'backend.log') -RedirectStandardError (Join-Path $logs 'backend-error.log')
    Wait-Until {
        if ($backend.HasExited) { throw "The backend could not start. See $logs." }
        Test-Backend
    } 90 "The backend did not become ready. See $logs."
}

& $adb start-server
if ($LASTEXITCODE -ne 0) { throw 'ADB could not start.' }
$current = @(Get-ProjectEmulator)
$background = @($current | Where-Object { $_.CommandLine -match '(?:^|\s)-no-window(?:\s|$)' })
if ($background.Count -gt 0) {
    $deviceAvd = (& $adb -s $device shell getprop ro.boot.qemu.avd_name | Out-String).Trim()
    if ($LASTEXITCODE -ne 0 -or $deviceAvd -ne $avdName) { throw 'The background Android device could not be identified safely.' }
    & $adb -s $device shell sync
    if ($LASTEXITCODE -ne 0) { throw 'Could not synchronize emulator data.' }
    & $adb -s $device emu kill
    Wait-Until { @(Get-ProjectEmulator).Count -eq 0 } 25 'The background emulator did not stop.'
    $current = @()
}

if ($current.Count -eq 0) {
    if ((& $adb devices) -match '^emulator-5554\s') { throw 'Port 5554 is already in use by another emulator.' }
    Write-Host 'Opening the Android emulator...'
    $arguments = @('-avd',$avdName,'-port','5554','-gpu','swiftshader','-accel','on','-no-snapshot','-no-audio','-no-boot-anim','-feature','-Vulkan')
    $logs = Join-Path $project 'data/startup'
    New-Item -ItemType Directory -Path $logs -Force | Out-Null
    Start-Process -FilePath $emulator -ArgumentList $arguments -WorkingDirectory (Split-Path -Parent $emulator) -WindowStyle Normal `
        -RedirectStandardOutput (Join-Path $logs 'emulator.log') -RedirectStandardError (Join-Path $logs 'emulator-error.log')
}

Wait-Until {
    if (-not ((& $adb devices) -match '^emulator-5554\s+device\s*$')) { return $false }
    (& $adb -s $device shell getprop sys.boot_completed | Out-String).Trim() -eq '1'
} 180 'Android did not finish starting. See data/startup/emulator-error.log.'

$deviceAvd = (& $adb -s $device shell getprop ro.boot.qemu.avd_name | Out-String).Trim()
if ($deviceAvd -ne $avdName) { throw 'The connected Android device is not the Pet Growth emulator.' }

$apkHash = Get-ApkHash $apk
$installedHashPath = Join-Path $project 'data/startup/installed-apk.sha256'
$installedHash = if (Test-Path -LiteralPath $installedHashPath) {
    (Get-Content -LiteralPath $installedHashPath -Raw).Trim()
}
if ($installedHash -ne $apkHash -or -not ((& $adb -s $device shell pm path com.petgrowth.pet_growth_app) -match '^package:')) {
    & $adb -s $device install -r $apk
    if ($LASTEXITCODE -ne 0) { throw 'The demo APK could not be installed.' }
    New-Item -ItemType Directory -Path (Split-Path -Parent $installedHashPath) -Force | Out-Null
    Set-Content -LiteralPath $installedHashPath -Value $apkHash -Encoding Ascii
}
& $adb -s $device shell wm dismiss-keyguard
& $adb -s $device shell am start -n com.petgrowth.pet_growth_app/.MainActivity
if ($LASTEXITCODE -ne 0) { throw 'The Pet Growth App could not be opened.' }
Wait-Until {
    [bool]((& $adb -s $device shell dumpsys activity activities) -match 'topResumedActivity=.*com\.petgrowth\.pet_growth_app/\.MainActivity')
} 45 'The Pet Growth App did not come to the foreground.'
