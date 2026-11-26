# Builds an x86_64 APK WITH the OpenVPN 3 engine, ONLY for running the engine on the Android emulator (WHPX/KVM)
# on a development PC. It is never handed to users: the real product is arm64-v8a (build-apk.ps1).
#
#   powershell -File D:\nexusvpn\tools\build-ovpn3-emulator-apk.ps1
#   -> D:\nexusvpn-release\emulator-x86_64\app-x86_64-ovpn3.apk
#
# What it can and cannot test (see docs\reports\rev-4-1-openvpn-integration.md, "emulator run"):
#   * the app, the Dart engine choice, the JNI glue, the OpenVPN 3 core and OpenSSL 3, VpnService, DNS / routes, events
#   * NOT the sing-box / Xray cores (libbox is arm64 only: connecting any non-OpenVPN profile would fail here)
# Needs an AVD with a google_apis x86_64 image (adb root works on it), and an OpenVPN server reachable from the guest
# (the emulator reaches the PC as 10.0.2.2).
$ErrorActionPreference = "Stop"
. "$PSScriptRoot\env.ps1" | Out-Null
& "$PSScriptRoot\build-ovpn3-deps.ps1" -X86
if ($LASTEXITCODE -ne 0) { throw "OpenVPN 3 dependencies failed" }
$env:OPENVPN_ENGINE = "1"
$env:OVPN_ABIS = "x86_64"
Push-Location "$PSScriptRoot\..\app"
try {
  flutter build apk --release --target-platform android-x64 --dart-define=OPENVPN_ENGINE=true
  if ($LASTEXITCODE -ne 0) { throw "build failed" }
} finally { Pop-Location; Remove-Item Env:OPENVPN_ENGINE, Env:OVPN_ABIS -ErrorAction SilentlyContinue }
$dst = "D:\nexusvpn-release\emulator-x86_64"
New-Item -ItemType Directory -Force $dst | Out-Null
Copy-Item "$PSScriptRoot\..\app\build\app\outputs\flutter-apk\app-release.apk" "$dst\app-x86_64-ovpn3.apk" -Force
Write-Host "emulator APK: $dst\app-x86_64-ovpn3.apk   (adb -s <emulator> install -r <apk>)"
