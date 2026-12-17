# Install the latest aip release for Windows (no GitHub account needed).
#   irm https://raw.githubusercontent.com/NikaGeospatial/homebrew-aip/main/install.ps1 | iex
# Optional: $env:AIP_VERSION = 'v0.1.0' to pin a release, $env:AIP_INSTALL_DIR to change the folder.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$repo = 'NikaGeospatial/homebrew-aip'
$dest = if ($env:AIP_INSTALL_DIR) { $env:AIP_INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA 'aip\bin' }
$arch = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64' } else { 'amd64' }
$asset = "aip_windows_$arch.exe"
$base = if ($env:AIP_VERSION) { "https://github.com/$repo/releases/download/$($env:AIP_VERSION)" } else { "https://github.com/$repo/releases/latest/download" }

$tmp = Join-Path ([IO.Path]::GetTempPath()) ("aip-install-" + [Guid]::NewGuid())
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
  Invoke-WebRequest -UseBasicParsing "$base/$asset" -OutFile (Join-Path $tmp $asset)
  Invoke-WebRequest -UseBasicParsing "$base/checksums.txt" -OutFile (Join-Path $tmp 'checksums.txt')
  $line = Get-Content (Join-Path $tmp 'checksums.txt') | Where-Object { $_ -match " $([regex]::Escape($asset))$" }
  $expected = ($line -split ' ')[0]
  $actual = (Get-FileHash (Join-Path $tmp $asset) -Algorithm SHA256).Hash.ToLower()
  if (-not $expected -or $expected -ne $actual) { throw 'aip install: checksum mismatch' }
  New-Item -ItemType Directory -Force -Path $dest | Out-Null
  Copy-Item (Join-Path $tmp $asset) (Join-Path $dest 'aip.exe') -Force
} finally {
  Remove-Item -Recurse -Force $tmp
}

$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (($userPath -split ';') -notcontains $dest) {
  [Environment]::SetEnvironmentVariable('Path', "$dest;$userPath", 'User')
  Write-Host "Added $dest to your user PATH (open a new terminal)."
}
& (Join-Path $dest 'aip.exe') version
