# Re-creates the PLACEHOLDER brand images in brand\ from mark.html using headless Edge.
# A real logo/icon does not need this: just replace brand\logo.png, icon.png, icon_foreground.png.
$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$brand = Join-Path (Split-Path -Parent (Split-Path -Parent $here)) "brand"
$edge = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
if (-not (Test-Path $edge)) { $edge = "C:\Program Files\Microsoft\Edge\Application\msedge.exe" }
$uri = ([Uri](Join-Path $here "mark.html")).AbsoluteUri
$prof = Join-Path $env:TEMP "nexus-brand-edge"
function Shot($query, $size, $out) {
  Start-Process -FilePath $edge -Wait -ArgumentList "--headless=new","--disable-gpu","--hide-scrollbars","--force-device-scale-factor=1",
    "--default-background-color=00000000","--window-size=$size,$size","--user-data-dir=$prof","--screenshot=$out","$uri`?$query"
  "wrote $out"
}
Shot "s=600&bg=1&glow=1" 1024 (Join-Path $brand "icon.png")
Shot "s=560" 1024 (Join-Path $brand "icon_foreground.png")
Shot "s=340&glow=1" 512 (Join-Path $brand "logo.png")
