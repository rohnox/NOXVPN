# Refreshes assets/flags from the flag-icons npm package (MIT) and regenerates lib/core/flags/flag_codes.g.dart.
# Usage:  powershell -File tools\gen-flags.ps1 [-Version 7.6.0]
param([string]$Version = "7.6.0")
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
$tmp = Join-Path $env:TEMP "flag-icons-$Version"
New-Item -ItemType Directory -Force $tmp | Out-Null
Invoke-WebRequest -Uri "https://registry.npmmirror.com/flag-icons/-/flag-icons-$Version.tgz" -OutFile "$tmp\f.tgz"
tar -xzf "$tmp\f.tgz" -C $tmp
$dst = Join-Path $root "app\assets\flags"
Remove-Item "$dst\*.svg" -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $dst | Out-Null
Get-ChildItem "$tmp\package\flags\4x3" -Filter *.svg | Where-Object { $_.BaseName -match '^[a-z]{2}$' } | Copy-Item -Destination $dst
Copy-Item "$tmp\package\LICENSE" (Join-Path $root "app\assets\licenses\flag-icons-LICENSE.txt") -Force
$codes = Get-ChildItem $dst -Filter *.svg | ForEach-Object { $_.BaseName.ToUpper() } | Sort-Object
$lines = @("// GENERATED from assets/flags/*.svg by tools/gen-flags.ps1 - do not edit by hand.", "// Flags: flag-icons $Version (MIT), see assets/licenses/flag-icons-LICENSE.txt.", "", "/// ISO 3166-1 alpha-2 codes (plus a few reserved ones such as EU) that have a bundled vector flag.", "const flagCodes = <String>{")
$row = @(); foreach ($c in $codes) { $row += "'$c'"; if ($row.Count -eq 14) { $lines += "  " + ($row -join ', ') + ","; $row = @() } }
if ($row.Count) { $lines += "  " + ($row -join ', ') + "," }
$lines += "};"
[IO.File]::WriteAllText((Join-Path $root "app\lib\core\flags\flag_codes.g.dart"), (($lines -join "`n") + "`n"), (New-Object Text.UTF8Encoding($false)))
Write-Host "$($codes.Count) flags"
