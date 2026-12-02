# Builds the Android core (libbox.aar): sing-box + Xray-core in ONE gomobile library.
#   powershell -File D:\nexusvpn\tools\build-core.ps1
# Output: app\android\app\libs\libbox.aar  (+ libbox.aar.sha256)
# Source: D:\nexusvpn-toolchain\src\sing-box-<ver> (tarball from GitHub, tag v<ver>), copied to a
# working folder (D:\nexusvpn-toolchain\build\core-src) where core\xraywrap is added and
# Xray-core is required. Two separate gomobile libraries cannot be shipped in one APK (both
# carry the same go.* classes and libgojni), so both cores are bound in one run.
# Same flags as sing-box's own cmd/internal/build_libbox, universal ABIs (armeabi-v7a, arm64-v8a, x86_64).
$ErrorActionPreference = "Stop"
$SingBoxVersion = "1.14.4"
$XrayVersion = "26.11.9"
$XrayCommit = "676eaf66f8f05d4d558ee7a74b4736623d3feeb9"   # tag v26.11.9 (no Go module tag is published)
$GomobileVersion = "v0.1.12"   # = github.com/sagernet/gomobile version in sing-box's go.mod
$Tags = "with_gvisor,with_quic,with_wireguard,with_utls,with_clash_api,with_openvpn,badlinkname,tfogo_checklinkname0"

. "$PSScriptRoot\env.ps1" | Out-Null
$env:ANDROID_NDK_HOME = "$env:ANDROID_HOME\ndk\28.2.13676358"
$env:CGO_ENABLED = "1"
$pristine = "D:\nexusvpn-toolchain\src\sing-box-$SingBoxVersion"
if (-not (Test-Path $pristine)) {
  $tgz = "D:\nexusvpn-toolchain\downloads\sing-box-$SingBoxVersion.tar.gz"
  & curl.exe -sL --fail --retry 3 -o $tgz "https://github.com/SagerNet/sing-box/archive/refs/tags/v$SingBoxVersion.tar.gz"
  & tar.exe -xzf $tgz -C "D:\nexusvpn-toolchain\src"
}
$src = "D:\nexusvpn-toolchain\build\core-src"
Write-Host "== working copy $src"
& robocopy.exe $pristine $src /MIR /XD build .git /NFL /NDL /NJH /NJS /NP | Out-Null
if ($LASTEXITCODE -ge 8) { throw "robocopy failed ($LASTEXITCODE)" }
& robocopy.exe "$PSScriptRoot\..\core\xraywrap" "$src\experimental\xraywrap" /MIR /NFL /NDL /NJH /NJS /NP | Out-Null
if ($LASTEXITCODE -ge 8) { throw "robocopy xraywrap failed ($LASTEXITCODE)" }

$out = Resolve-Path "$PSScriptRoot\..\app\android\app" | ForEach-Object { Join-Path $_ "libs" }
New-Item -ItemType Directory -Force $out | Out-Null

Write-Host "== gomobile $GomobileVersion"
& go install "github.com/sagernet/gomobile/cmd/gomobile@$GomobileVersion"
if ($LASTEXITCODE -ne 0) { throw "gomobile install failed" }
& go install "github.com/sagernet/gomobile/cmd/gobind@$GomobileVersion"
if ($LASTEXITCODE -ne 0) { throw "gobind install failed" }
$env:Path = "$env:GOPATH\bin;$env:Path"

Push-Location $src
try {
  Write-Host "== add Xray-core $XrayVersion ($XrayCommit)"
  & go get "github.com/xtls/xray-core@$XrayCommit"
  if ($LASTEXITCODE -ne 0) { throw "go get xray-core failed" }
  & go mod tidy
  if ($LASTEXITCODE -ne 0) { throw "go mod tidy failed" }
  Write-Host "== gomobile bind (this takes a while)"
  # Windows PowerShell 5.1 mangles native arguments that contain '=', '.' or spaces, and
  # gomobile panics on cmd.exe's hidden "=D:" variables, so the process is started directly
  # with an exact command line.
  $ld = "-X github.com/sagernet/sing-box/constant.Version=$SingBoxVersion " +
    "-X github.com/xtls/xray-core/core.build=nexus " +
    "-X runtime.godebugDefault=multipathtcp=0,tlssha1=1 -checklinkname=0 -s -w -buildid="
  # Build each ABI sequentially (on Windows gomobile's parallel multi-target build collides in build\),
  # then merge all jni/<abi>/*.so files into one universal libbox.aar.
  $abiTargets = @("android/arm", "android/arm64", "android/amd64")
  $stage = Join-Path $env:TEMP "libbox-universal-stage"
  if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
  New-Item -ItemType Directory -Force $stage | Out-Null
  $parts = @()
  foreach ($t in $abiTargets) {
    $safe = $t.Replace('/', '-')
    $partAar = Join-Path $stage "libbox-$safe.aar"
    Write-Host "== gomobile bind $t"
    if (Test-Path "$src\build") { Remove-Item -Recurse -Force "$src\build" }
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = "$env:GOPATH\bin\gomobile.exe"
    $psi.Arguments = "bind -v -o `"$partAar`" -target $t -androidapi 24 " +
      "-javapkg=io.nekohasekai -libname=box -trimpath -buildvcs=false -ldflags=`"$ld`" -tags=$Tags " +
      "./experimental/libbox ./experimental/xraywrap"
    $psi.WorkingDirectory = $src
    $psi.UseShellExecute = $false
    foreach ($k in @($psi.EnvironmentVariables.Keys)) { if ($k.StartsWith('=')) { $psi.EnvironmentVariables.Remove($k) } }
    $p = [System.Diagnostics.Process]::Start($psi)
    $p.WaitForExit()
    if ($p.ExitCode -ne 0) { throw "gomobile bind ($t) failed ($($p.ExitCode))" }
    $parts += $partAar
  }
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  $mergedDir = Join-Path $stage "merged"
  [System.IO.Compression.ZipFile]::ExtractToDirectory($parts[0], $mergedDir)
  for ($i = 1; $i -lt $parts.Count; $i++) {
    $tmpDir = Join-Path $stage "part-$i"
    [System.IO.Compression.ZipFile]::ExtractToDirectory($parts[$i], $tmpDir)
    Copy-Item -Path (Join-Path $tmpDir "jni\*") -Destination (Join-Path $mergedDir "jni") -Recurse -Force
  }
  $finalAar = Join-Path $out "libbox.aar"
  if (Test-Path $finalAar) { Remove-Item -Force $finalAar }
  [System.IO.Compression.ZipFile]::CreateFromDirectory($mergedDir, $finalAar, [System.IO.Compression.CompressionLevel]::Optimal, $false)
  Remove-Item -Recurse -Force $stage
} finally { Pop-Location }

$h = (Get-FileHash "$out\libbox.aar" -Algorithm SHA256).Hash.ToLower()
"$h  libbox.aar  sing-box $SingBoxVersion + xray-core $XrayVersion  abis=armeabi-v7a,arm64-v8a,x86_64  tags=$Tags" | Set-Content "$out\libbox.aar.sha256"
Write-Host "== done: $out\libbox.aar ($([math]::Round((Get-Item "$out\libbox.aar").Length/1MB,1)) MB) sha256 $h"
