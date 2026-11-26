# Sets up the build environment for THIS PowerShell session only (nothing system-wide).
# Usage:  . D:\nexusvpn\tools\env.ps1      (note the leading dot)
#
# Google (pub.dev, storage.googleapis.com, dl.google.com, go.dev/dl) is blocked from this
# network, so official mirrors are used. On GitHub Actions none of this is needed.
$tc = "D:\nexusvpn-toolchain"
$shared = "D:\v2rayng-toolchain"          # JDK 21 + Android SDK, reused from the v2rayNG project

$env:JAVA_HOME = "$shared\jdk-21"
$env:ANDROID_HOME = "$shared\android-sdk"
$env:ANDROID_SDK_ROOT = "$shared\android-sdk"
$env:GRADLE_USER_HOME = "$tc\gradle-home"
$env:GOROOT = "$tc\go"
$env:GOPATH = "$tc\gopath"
$env:GOPROXY = "https://goproxy.cn,direct"
$env:GOFLAGS = "-modcacherw"
$env:PUB_CACHE = "$tc\pub-cache"
$env:PUB_HOSTED_URL = "https://pub.flutter-io.cn"
$env:FLUTTER_STORAGE_BASE_URL = "https://storage.flutter-io.cn"
$env:FLUTTER_SUPPRESS_ANALYTICS = "true"
$env:DART_SUPPRESS_ANALYTICS = "true"

$add = @("$tc\flutter\bin", "$tc\go\bin", "$tc\mingit\cmd", "$env:JAVA_HOME\bin", "$env:ANDROID_HOME\platform-tools", "$env:PUB_CACHE\bin")
$env:Path = (($add + ($env:Path -split ';')) | Where-Object { $_ } | Select-Object -Unique) -join ';'
Write-Host "nexusvpn env ready (flutter, dart, go, git, java on PATH; mirrors set)"
