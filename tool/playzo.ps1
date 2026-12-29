[CmdletBinding()]
param(
    [Parameter(Position=0)]
    [ValidateSet('Check','Preview','Emulator','Usb','UsbApk','Apk','Release','Contract')]
    [string]$Task = 'Check',
    [string]$ApiUrl,
    [string]$Device
)

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\environment.ps1"
$root = Split-Path -Parent $PSScriptRoot

function Invoke-PlayzoFlutter {
    & flutter.bat @args
    if ($LASTEXITCODE -ne 0) { throw "Flutter failed ($LASTEXITCODE)." }
}
function Test-PlayzoApp {
    Invoke-PlayzoFlutter analyze --no-pub
    Invoke-PlayzoFlutter test --no-pub --reporter expanded
}
function Invoke-PlayzoAdb {
    & adb.exe -s $Device @args
    if ($LASTEXITCODE -ne 0) { throw 'ADB command failed. Check the selected device.' }
}

Push-Location -LiteralPath $root
try {
    if (!(Test-Path -LiteralPath '.dart_tool\package_config.json')) {
        Invoke-PlayzoFlutter pub get
    }
    $defines = @()
    if ($ApiUrl) { $defines += "--dart-define=API_BASE_URL=$ApiUrl" }
    switch ($Task) {
        'Check' { Test-PlayzoApp }
        'Contract' {
            Invoke-PlayzoFlutter test --no-pub --dart-define=PLAYZO_E2E=http://127.0.0.1:8116/api/v1 test/api_flow_test.dart
        }
        'Preview' {
            Invoke-PlayzoFlutter run -d web-server --web-hostname=127.0.0.1 --web-port=8118 @defines
        }
        'Apk' { Invoke-PlayzoFlutter build apk --debug @defines }
        'Emulator' {
            if (!$Device) { $Device = 'emulator-5554' }
            Invoke-PlayzoFlutter run -d $Device @defines
        }
        { $_ -in @('Usb','UsbApk') } {
            if (!$Device) {
                $phones = @(adb.exe devices | ForEach-Object {
                    if ($_ -match '^(\S+)\s+device$' -and !$Matches[1].StartsWith('emulator-')) { $Matches[1] }
                })
                if ($phones.Count -ne 1) { throw 'Connect one Android phone with USB debugging, or use -Device SERIAL.' }
                $Device = $phones[0]
            }
            if ($ApiUrl -match '^http://127\.0\.0\.1:8000/') {
                Invoke-PlayzoAdb reverse tcp:8000 tcp:8000
            }
            if ($Task -eq 'UsbApk') {
                if ($ApiUrl) { throw 'The prebuilt APK uses playzo.mutasemjaber.online. Use Usb to compile against a different URL.' }
                $abis = Invoke-PlayzoAdb shell getprop ro.product.cpu.abilist
                if ($abis -notmatch 'arm64-v8a') { throw 'The USB APK targets ARM64. Use Usb to compile for this device.' }
                $apk = Join-Path $root 'build\preview\Playzo-Android-arm64.apk'
                if (!(Test-Path -LiteralPath $apk)) { throw 'USB APK not found. Run the Usb task instead.' }
                Invoke-PlayzoAdb install -r $apk
                Invoke-PlayzoAdb shell am start -n com.playzo.mutasem/.MainActivity
            } else {
                Invoke-PlayzoFlutter run -d $Device @defines
            }
            break
        }
        'Release' {
            if (!$ApiUrl) { $ApiUrl = 'https://playzo.mutasemjaber.online/api/v1' }
            if (!$ApiUrl -or $ApiUrl -notmatch '^https://[^/]+(/.*)?/api/v1/?$') {
                throw 'Release requires -ApiUrl with the production HTTPS URL ending in /api/v1.'
            }
            if (!(Test-Path -LiteralPath 'android\key.properties')) { throw 'Configure the private upload key in android/key.properties.' }
            Test-PlayzoApp
            $version = ((Get-Content pubspec.yaml | Select-String '^version:').Line -split ' ')[1]
            Invoke-PlayzoFlutter build appbundle --release --obfuscate "--split-debug-info=build/symbols/$version" @defines
            Copy-Item -LiteralPath 'build/app/outputs/mapping/release/mapping.txt' -Destination "build/symbols/$version/mapping.txt"
        }
    }
} finally {
    Pop-Location
}
