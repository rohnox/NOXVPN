# Applies the brand folder (brand\) to the app: checks it, then generates the in-app config, Android name,
# icons, notification/tile/shortcut icons and the splash. Safe to run again and again.
#   powershell -File D:\nexusvpn\tools\apply-brand.ps1            apply
#   powershell -File D:\nexusvpn\tools\apply-brand.ps1 -Check     only verify the brand was applied
#   powershell -File D:\nexusvpn\tools\apply-brand.ps1 -Strict    release mode: placeholders are errors
# The generated files are not committed; tools\build-apk.ps1 and the GitHub workflow run this themselves.
param([switch]$Check, [switch]$Strict)
$ErrorActionPreference = "Stop"
. "$PSScriptRoot\env.ps1" | Out-Null
Push-Location "$PSScriptRoot\..\app"
try {
  $a = @()
  if ($Check) { $a += "--check" }
  if ($Strict) { $a += "--strict" }
  dart run tool/apply_brand.dart @a
  if ($LASTEXITCODE -ne 0) { throw "apply_brand failed (see the messages above)" }
} finally { Pop-Location }
