# Builds the release APKs, checks the signature and copies them to D:\nexusvpn-release\<version>\
#   powershell -File D:\nexusvpn\tools\build-apk.ps1            build with the current version
#   powershell -File D:\nexusvpn\tools\build-apk.ps1 -Bump      +1 build number first (do this for every APK you hand out)
#
# Output per version (since 0.2.0 the sing-box core exists for arm64 only):
#   <name>-<ver>-arm64-v8a.apk     for almost all phones made after 2017 (send this one)
#   SHA256SUMS.txt                 checksums, so a customer/admin can verify the file
# Always hand out the arm64-v8a file: its version code (2000+N) is above the old universal ones.
#
#   powershell -File D:\nexusvpn\tools\build-apk.ps1 -Bump -OpenVpn
#                    TEST build with the OpenVPN 3 engine switched on (an override, NOT the committed default
#                    "openvpn_enabled: false"): compiles libovpnengine.so and passes --dart-define=OPENVPN_ENGINE=true.
#                    Output goes to its own folder D:\nexusvpn-release\<ver>-ovpn3\. The third-party sources are fetched and
#                    built on first use (tools\build-ovpn3-deps.ps1). See docs\reports\rev-4-1-openvpn-integration.md.
param([switch]$Bump, [switch]$SkipBuild, [switch]$AllowDebugKey, [switch]$OpenVpn)
$ErrorActionPreference = "Stop"
. "$PSScriptRoot\env.ps1" | Out-Null
$app = Resolve-Path "$PSScriptRoot\..\app"
# Releases are signed with the RELEASE key (v2 + v3). Without it the build is refused, unless -AllowDebugKey (test builds only).
$keyProps = if ($env:ANDROID_SIGNING_PROPS) { $env:ANDROID_SIGNING_PROPS } else { "<your-signing-folder>\key.properties" }
if (-not (Test-Path $keyProps) -and -not $AllowDebugKey) { throw "release signing key not found ($keyProps). Refusing to build a debug-signed APK; pass -AllowDebugKey for a test build." }
if (Test-Path $keyProps) { $env:ANDROID_SIGNING_PROPS = $keyProps }
$pub = Join-Path $app "pubspec.yaml"

if ($Bump) {
  $t = [IO.File]::ReadAllText($pub)
  $m = [regex]::Match($t, '(?m)^version:\s*([\d.]+)\+(\d+)')
  $new = "version: $($m.Groups[1].Value)+$([int]$m.Groups[2].Value + 1)"
  $t = $t.Substring(0, $m.Index) + $new + $t.Substring($m.Index + $m.Length)
  [IO.File]::WriteAllText($pub, $t, (New-Object Text.UTF8Encoding $false))
  Write-Host "bumped to $new"
}
$v = [regex]::Match([IO.File]::ReadAllText($pub), '(?m)^version:\s*([\d.]+)\+(\d+)')
$ver = "$($v.Groups[1].Value)-$($v.Groups[2].Value)"
$buildArgs = @()
if ($OpenVpn) {
  # TEST build: the native OpenVPN 3 engine is compiled in (Gradle reads OPENVPN_ENGINE) and the Dart flag is switched on.
  # brand.yaml stays "openvpn_enabled: false"; nothing committed changes.
  if (-not $env:NATIVE_DEPS) { $env:NATIVE_DEPS = 'D:\nexusvpn-toolchain\native' }
  if (-not (Test-Path "$env:NATIVE_DEPS\openssl-arm64\lib\libcrypto.a")) { & "$PSScriptRoot\build-ovpn3-deps.ps1"; if ($LASTEXITCODE -ne 0) { throw 'OpenVPN 3 dependencies failed' } }
  $env:OPENVPN_ENGINE = '1'
  $buildArgs += '--dart-define=OPENVPN_ENGINE=true'
  $ver = "$ver-ovpn3"
} else { Remove-Item Env:OPENVPN_ENGINE -ErrorAction SilentlyContinue }

Push-Location $app
try {
  # the brand folder (brand\) is turned into the app's name, icons and config first (safe to repeat); the
  # build itself refuses to start if this was skipped. Placeholders (app id, name, salt) are only warnings
  # here; the GitHub workflow runs it with --strict on release tags.
  $ErrorActionPreference = "Continue"   # warnings go to stderr, which "Stop" would turn into an error in PowerShell 5.1
  dart run tool/apply_brand.dart
  if ($LASTEXITCODE -ne 0) { throw "the brand is not valid (see the messages above)" }
  $brandPrefix = (dart run tool/apply_brand.dart --print file_prefix 2>$null | Out-String).Trim()
  $ErrorActionPreference = "Stop"
  if (-not $SkipBuild) {
    $ErrorActionPreference = "Continue"
    Remove-Item (Join-Path $app "build\app\outputs\flutter-apk\*.apk") -ErrorAction SilentlyContinue
    flutter build apk --release --split-per-abi --target-platform android-arm64 @buildArgs
    if ($LASTEXITCODE -ne 0) { throw "build failed" }
    $ErrorActionPreference = "Stop"
  }
} finally { Pop-Location }

$outDir = Join-Path $app "build\app\outputs\flutter-apk"
$rel = "D:\nexusvpn-release\$ver"
New-Item -ItemType Directory -Force $rel | Out-Null
$name = $brandPrefix
$map = [ordered]@{ "app-arm64-v8a-release.apk" = "arm64-v8a" }
$apksigner = Get-ChildItem "$env:ANDROID_HOME\build-tools" -Recurse -Filter apksigner.bat | Sort-Object FullName -Descending | Select-Object -First 1
$sums = @()
foreach ($src in $map.Keys) {
  $f = Join-Path $outDir $src
  if (-not (Test-Path $f)) { Write-Host "missing $src"; continue }
  $dst = Join-Path $rel "$name-$ver-$($map[$src]).apk"
  Copy-Item $f $dst -Force
  # apksigner.bat's exit code is unreliable on Windows; judge by its output.
  $out = (& $apksigner.FullName verify --verbose --print-certs $dst 2>&1 | Out-String)
  if ($out -notmatch '(?m)^Verifies') { throw "signature check failed for $dst`n$out" }
  # the key must give v2 AND v3 signatures (v1 is not needed from minSdk 24; v4 is optional)
  if ($out -notmatch 'Verified using v2 scheme \(APK Signature Scheme v2\): true') { throw "no v2 signature on $dst`n$out" }
  if ($out -notmatch 'Verified using v3 scheme \(APK Signature Scheme v3\): true') { throw "no v3 signature on $dst`n$out" }
  $cert = [regex]::Match($out, 'SHA-256 digest: ([0-9a-f]+)').Groups[1].Value
  $sha = (Get-FileHash $dst -Algorithm SHA256).Hash.ToLower()
  $sums += "$sha  $(Split-Path $dst -Leaf)"
  "{0,-40} {1,6} MB  signer sha256 {2}" -f (Split-Path $dst -Leaf), [math]::Round((Get-Item $dst).Length / 1MB, 1), $cert
}
[IO.File]::WriteAllLines((Join-Path $rel "SHA256SUMS.txt"), $sums)
$releaseKey = (Test-Path "<your-signing-folder>\key.properties")
Write-Host ("`nrelease folder: $rel  (signed with " + $(if ($releaseKey) { "the RELEASE key" } else { "the DEBUG key - test only" }) + ")")
