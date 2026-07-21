#Requires -Version 5.1
<#
.SYNOPSIS
  Downloads and extracts the latest TSWoW repack into forge/tswow-install/
.DESCRIPTION
  For AI agents / automated setup. Does not run the installer exe (no UAC).
  Safe to re-run: skips download if installer already present.
#>
$ErrorActionPreference = 'Stop'
$ForgeRoot = Split-Path -Parent $PSScriptRoot
$Downloads = Join-Path $ForgeRoot '_downloads'
$InstallDir = Join-Path $ForgeRoot 'tswow-install'
$ExtractDir = Join-Path $ForgeRoot '_extract'

New-Item -ItemType Directory -Force -Path $Downloads | Out-Null

function Get-LatestInstallerUrl {
    $release = Invoke-RestMethod -Uri 'https://api.github.com/repos/tswow/tswow/releases/latest'
    $asset = $release.assets | Where-Object { $_.name -like 'tswow-installer-*.exe' } | Select-Object -First 1
    if (-not $asset) { throw 'No tswow-installer asset found on latest release' }
    return @{ Url = $asset.browser_download_url; Name = $asset.name }
}

function Ensure-7Zip {
    $7za = Join-Path $Downloads '7za.exe'
    if (Test-Path $7za) { return $7za }
    Write-Host 'Downloading portable 7-Zip...'
    $zip = Join-Path $Downloads '7za920.zip'
    Invoke-WebRequest -Uri 'https://www.7-zip.org/a/7za920.zip' -OutFile $zip -UseBasicParsing
    Expand-Archive -Path $zip -DestinationPath (Join-Path $Downloads '7za') -Force
    Copy-Item (Join-Path $Downloads '7za\7za.exe') $7za
    return $7za
}

if (Test-Path (Join-Path $InstallDir 'bin\node\node.exe')) {
    Write-Host "TSWoW already present at $InstallDir — skipping install."
    exit 0
}

$info = Get-LatestInstallerUrl
$installer = Join-Path $Downloads $info.Name

if (-not (Test-Path $installer)) {
    Write-Host "Downloading $($info.Name) ..."
    Invoke-WebRequest -Uri $info.Url -OutFile $installer -UseBasicParsing
}

$7za = Ensure-7Zip

if (Test-Path $ExtractDir) { Remove-Item -Recurse -Force $ExtractDir }
New-Item -ItemType Directory -Force -Path $ExtractDir | Out-Null

Write-Host 'Extracting (may take a few minutes)...'
& $7za x $installer "-o$ExtractDir" -y | Out-Null
if ($LASTEXITCODE -gt 1) { throw "7za extract failed with exit $LASTEXITCODE" }

$inner = Join-Path $ExtractDir 'tswow-install'
if (-not (Test-Path $inner)) { throw "Expected tswow-install folder inside archive" }

if (Test-Path $InstallDir) { Remove-Item -Recurse -Force $InstallDir }
Move-Item $inner $InstallDir

# node.conf template
$confExample = Join-Path $ForgeRoot 'node.conf.example'
$confTarget = Join-Path $InstallDir 'node.conf'
if ((Test-Path $confExample) -and -not (Test-Path $confTarget)) {
    Copy-Item $confExample $confTarget
    Write-Host 'Created node.conf from node.conf.example — edit Default.Client'
}

Remove-Item -Recurse -Force $ExtractDir -ErrorAction SilentlyContinue
Write-Host "OK: TSWoW installed to $InstallDir"
