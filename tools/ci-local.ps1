# Runs the same checks as the GitHub CI workflow, on this machine.
#   powershell -File D:\nexusvpn\tools\ci-local.ps1            checks + tests + goldens
#   powershell -File D:\nexusvpn\tools\ci-local.ps1 -Apk       ... and build a test APK
param([switch]$Apk)
$ErrorActionPreference = "Continue"
. "$PSScriptRoot\env.ps1" | Out-Null
Push-Location "$PSScriptRoot\..\app"
$failed = @()
function Step($name, [scriptblock]$cmd) {
  Write-Host "`n=== $name" -ForegroundColor Cyan
  & $cmd
  if ($LASTEXITCODE -ne 0) { $script:failed += $name; Write-Host "FAILED: $name" -ForegroundColor Red }
}
try {
  Step "pub get"          { flutter pub get }
  Step "brand check"      { dart run tool/validate_brand.dart }
  Step "apply brand"      { dart run tool/apply_brand.dart }
  Step "l10n keys"        { dart run tool/check_l10n.dart }
  Step "format"           { dart format --line-length 120 --output=none --set-exit-if-changed (Get-ChildItem lib, test, tool -Recurse -Filter *.dart | Where-Object { $_.FullName -notmatch '\\l10n\\gen\\|\.g\.dart$' } | ForEach-Object FullName) }
  Step "analyze"          { flutter analyze }
  Step "tests"            { flutter test --exclude-tags "golden,e2e" }
  Step "goldens"          { flutter test --tags golden }
  $py = "D:\nexusvpn-toolchain\server-venv\Scripts\python.exe"
  if ((Test-Path $py) -and (Test-Path ..\server)) {
    Step "shop server tests" { Push-Location ..\server; try { & $py -m pytest -q -p no:cacheprovider } finally { Pop-Location } }
  } else { Write-Host "shop server tests skipped (no $py)" -ForegroundColor Yellow }
  if ($Apk) { Step "build test APK" { flutter build apk --release --target-platform android-arm,android-arm64,android-x64 } }
} finally { Pop-Location }
if ($failed.Count) { Write-Host "`nCI FAILED: $($failed -join ', ')" -ForegroundColor Red; exit 1 }
Write-Host "`nCI OK" -ForegroundColor Green
