# Dot-source this script to use the SDKs installed on this workstation.
$playzoSdk = Join-Path $env:LOCALAPPDATA 'Playzo\sdk'
$entries = @()
if (Test-Path -LiteralPath "$playzoSdk\flutter\bin\flutter.bat") {
    $env:FLUTTER_ROOT = "$playzoSdk\flutter"
    $entries += "$env:FLUTTER_ROOT\bin"
}
if (Test-Path -LiteralPath "$playzoSdk\jdk\bin\java.exe") {
    $env:JAVA_HOME = "$playzoSdk\jdk"
    $entries += "$env:JAVA_HOME\bin"
}
if (Test-Path -LiteralPath "$playzoSdk\android\platform-tools\adb.exe") {
    $env:ANDROID_HOME = "$playzoSdk\android"
    $env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
    $entries += "$env:ANDROID_HOME\platform-tools", "$env:ANDROID_HOME\emulator", "$env:ANDROID_HOME\cmdline-tools\latest\bin"
}
$env:Path = (@($entries) + @($env:Path)) -join ';'
$env:FLUTTER_SUPPRESS_ANALYTICS = 'true'
$env:DART_SUPPRESS_ANALYTICS = 'true'
