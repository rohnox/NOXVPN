# Fetches and builds the third-party pieces of the OpenVPN 3 engine (arm64-v8a only) into
#   D:\nexusvpn-toolchain\native\
#     openvpn3\        upstream OpenVPN 3 core (pinned commit), MPL-2.0 (we use the MPL-2.0 side of its dual licence)
#     asio\            asio 1.24.0 + the 7 patches OpenVPN 3 ships (deps\asio\patches), Boost licence
#     lz4\             lz4 1.8.3 (BSD-2-Clause, library part only)
#     openssl-arm64\   OpenSSL 3.5.9 (LTS, Apache-2.0): include\ + lib\libssl.a + lib\libcrypto.a
# Every download is checked against a pinned SHA-256. Nothing is taken from a "latest" URL.
#   powershell -File D:\nexusvpn\tools\build-ovpn3-deps.ps1 [-Force]
#
# The Android Gradle build (app\android\app\src\main\cpp\CMakeLists.txt) only READS this folder; it never
# downloads anything. Override the location with env NATIVE_DEPS.
#
# Needs: the NDK (28.2) and "Git for Windows" (its bash + perl: C:\Program Files\Git). The perl of Git for
# Windows is a trimmed one that lacks three modules OpenSSL's Configure loads (Locale::Maketext::Simple,
# ExtUtils::MakeMaker, Pod::Usage); tiny stand-ins are generated in the build folder (they are only used for
# "--help" texts and a program lookup, never for code generation).
#   -X86  also builds OpenSSL for x86_64: ONLY for running the engine on the Android emulator (tools\ovpn3-emulator-test.ps1);
#         the shipped APK is arm64-v8a only.
param([switch]$Force, [switch]$X86)
$ErrorActionPreference = "Stop"
. "$PSScriptRoot\env.ps1" | Out-Null

$root = if ($env:NATIVE_DEPS) { $env:NATIVE_DEPS } else { "D:\nexusvpn-toolchain\native" }
$dl = "D:\nexusvpn-toolchain\downloads\ovpn3"
$build = "D:\nexusvpn-toolchain\build\ovpn3"
$ndk = "$env:ANDROID_HOME\ndk\28.2.13676358"
$bash = "C:\Program Files\Git\usr\bin\bash.exe"
New-Item -ItemType Directory -Force $root, $dl, $build | Out-Null

# name, file name, url, sha256 (from openvpn3 deps\lib-versions for asio/lz4; from the GitHub release page for OpenSSL;
# computed once for the pinned openvpn3 commit = tag release/3.11.8)
$pins = @(
  @{ n = "openvpn3"; f = "openvpn3-4f3bdef.tar.gz"; u = "https://github.com/OpenVPN/openvpn3/archive/4f3bdef73245d4ee9e8216c5d65baccc9568f6ef.tar.gz"; h = "522faf3f7485117423a9c398606062105c4453c11d4d5ebab45e7c209cc3a9ef" },
  @{ n = "asio"; f = "asio-1-24-0.tar.gz"; u = "https://github.com/chriskohlhoff/asio/archive/asio-1-24-0.tar.gz"; h = "cbcaaba0f66722787b1a7c33afe1befb3a012b5af3ad7da7ff0f6b8c9b7a8a5b" },
  @{ n = "lz4"; f = "lz4-1.8.3.tar.gz"; u = "https://github.com/lz4/lz4/archive/v1.8.3.tar.gz"; h = "33af5936ac06536805f9745e0b6d61da606a1f8b4cc5c04dd3cbaca3b9b4fc43" },
  @{ n = "openssl"; f = "openssl-3.5.9.tar.gz"; u = "https://github.com/openssl/openssl/releases/download/openssl-3.5.9/openssl-3.5.9.tar.gz"; h = "603f5602e2eef00d77fbd429d34dcd5822bb301757a1bc9cdb24c670f1eb859a" }
)
foreach ($p in $pins) {
  $file = Join-Path $dl $p.f
  if (-not (Test-Path $file)) {
    Write-Host "download $($p.f)"
    & curl.exe -sL --fail --retry 3 --max-time 900 -o $file $p.u
    if ($LASTEXITCODE -ne 0) { throw "download failed: $($p.u)" }
  }
  $got = (Get-FileHash $file -Algorithm SHA256).Hash.ToLower()
  if ($got -ne $p.h) { Remove-Item $file; throw "SHA-256 mismatch for $($p.f): got $got, expected $($p.h)" }
}

function Expand-Pinned($pin, $dest) {
  if ((Test-Path $dest) -and -not $Force) { return $false }
  if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
  $tmp = Join-Path $build ("x-" + $pin.n)
  if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }
  New-Item -ItemType Directory -Force $tmp | Out-Null
  & tar.exe -xzf (Join-Path $dl $pin.f) -C $tmp
  $inner = Get-ChildItem $tmp -Directory | Select-Object -First 1
  Move-Item $inner.FullName $dest
  Remove-Item -Recurse -Force $tmp
  return $true
}

# 1. OpenVPN 3 core (read-only source)
Expand-Pinned $pins[0] "$root\openvpn3" | Out-Null

# 2. asio + OpenVPN 3's patches
if (Expand-Pinned $pins[1] "$root\asio") {
  Push-Location "$root\asio"
  try {
    foreach ($patch in Get-ChildItem "$root\openvpn3\deps\asio\patches\*.patch" | Sort-Object Name) {
      & git.exe apply --whitespace=nowarn -p1 $patch.FullName
      if ($LASTEXITCODE -ne 0) { throw "asio patch failed: $($patch.Name)" }
    }
  } finally { Pop-Location }
}

# 3. lz4
Expand-Pinned $pins[2] "$root\lz4" | Out-Null

# 4. OpenSSL 3 for arm64 (static)
$targets = @(@{ cfg = "android-arm64"; dir = "openssl-arm64"; name = "arm64" })
if ($X86) { $targets += @{ cfg = "android-x86_64"; dir = "openssl-x86_64"; name = "x86_64 (emulator tests only, never shipped)" } }
foreach ($target in $targets) {
$sslOut = "$root\$($target.dir)"
if ($Force -or -not (Test-Path "$sslOut\lib\libcrypto.a")) {
  $src = "$build\openssl-3.5.9"
  if (Test-Path $src) { Remove-Item -Recurse -Force $src }
  Expand-Pinned $pins[3] $src | Out-Null
  $stub = "$build\perl-stub"
  New-Item -ItemType Directory -Force "$stub\Locale\Maketext", "$stub\ExtUtils", "$stub\Pod" | Out-Null
  Set-Content "$stub\Locale\Maketext\Simple.pm" -Encoding ascii -Value @'
package Locale::Maketext::Simple;
use strict; our $VERSION = '0.21';
sub import { my $caller = caller; no strict 'refs'; *{"${caller}::loc"} = sub { my $s = shift; $s =~ s/\[_(\d+)\]/$_[$1-1]/g; $s }; *{"${caller}::loc_lang"} = sub { 1 }; }
1;
'@
  Set-Content "$stub\ExtUtils\MakeMaker.pm" -Encoding ascii -Value @'
package ExtUtils::MakeMaker;
use strict; our $VERSION = '7.70';
package MM;
sub maybe_command { my ($c,$f)=@_; return (-f $f && -x $f) ? $f : undef; }
1;
'@
  Set-Content "$stub\Pod\Usage.pm" -Encoding ascii -Value @'
package Pod::Usage;
use strict; our $VERSION = '2.03';
sub import { my $caller = caller; no strict 'refs'; *{"${caller}::pod2usage"} = sub { exit 2 }; }
1;
'@
  # make (a native Windows exe) starts perl without our PERL5LIB, so the stand-ins also go into the build tree
  Copy-Item "$stub\*" $src -Recurse -Force
  Copy-Item "$stub\*" "$src\util\perl" -Recurse -Force
  function ToPosix($p) { "/" + $p.Substring(0, 1).ToLower() + $p.Substring(2).Replace("\", "/") }
  $ndkP = ToPosix $ndk; $srcP = ToPosix $src; $stubP = ToPosix $stub; $outP = ToPosix "$build\ossl-out"
  # Small feature set: what OpenVPN 3 needs (TLS, X.509, AES-GCM/CBC, ChaCha20-Poly1305, HMAC, SHA-2, EC, RSA).
  $sh = @"
set -e
export PERL5LIB=$stubP
export ANDROID_NDK_ROOT=$ndkP
export PATH=`$ANDROID_NDK_ROOT/toolchains/llvm/prebuilt/windows-x86_64/bin:`$ANDROID_NDK_ROOT/prebuilt/windows-x86_64/bin:/usr/bin:`$PATH
cd $srcP
perl ./Configure $($target.cfg) -D__ANDROID_API__=24 no-shared no-tests no-apps no-docs no-comp no-dso no-engine no-legacy no-module no-ssl3 no-ssl3-method no-weak-ssl-ciphers no-srp no-psk no-dtls no-cms no-ct no-ocsp no-ts no-rfc3779 no-gost no-idea no-seed no-rc5 no-md2 no-mdc2 no-sctp no-quic no-unit-test no-fuzz-afl no-fuzz-libfuzzer --prefix=$outP --openssldir=/data/local/tmp/ssl > $srcP/../conf.log 2>&1
make -j8 build_libs > $srcP/../make.log 2>&1
"@
  $f = "$build\ossl-build.sh"
  [IO.File]::WriteAllText($f, $sh.Replace("`r`n", "`n"))
  Write-Host "building OpenSSL 3.5.9 for $($target.name) (a few minutes)"
  & $bash $f
  if ($LASTEXITCODE -ne 0) { throw "OpenSSL build failed, see $build\make.log" }
  New-Item -ItemType Directory -Force "$sslOut\include\openssl", "$sslOut\lib" | Out-Null
  Copy-Item "$src\include\openssl\*.h" "$sslOut\include\openssl\" -Force
  Copy-Item "$src\libssl.a", "$src\libcrypto.a" "$sslOut\lib\" -Force
  Copy-Item "$src\LICENSE.txt" "$sslOut\LICENSE.txt" -Force
}
}
Write-Host "OpenVPN 3 dependencies ready in $root"
Get-ChildItem $root -Directory | ForEach-Object { "  " + $_.Name }
