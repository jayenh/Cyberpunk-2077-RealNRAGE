<#
.SYNOPSIS
  Copies the mod (everything under mod\) into the Cyberpunk 2077 game folder.

.EXAMPLE
  .\tools\deploy.ps1 -GameDir "C:\Program Files (x86)\Steam\steamapps\common\Cyberpunk 2077"
  .\tools\deploy.ps1 -GameDir "D:\Games\Cyberpunk 2077" -Launch
  .\tools\deploy.ps1 -GameDir "D:\Games\Cyberpunk 2077" -NoDev   # leave out the developer CET hotkeys
#>
param(
    [Parameter(Mandatory = $true)][string]$GameDir,
    [switch]$Launch,
    [switch]$NoDev
)

$ErrorActionPreference = 'Stop'
$source = Join-Path $PSScriptRoot '..\mod' | Resolve-Path

if (-not (Test-Path (Join-Path $GameDir 'bin\x64\Cyberpunk2077.exe'))) {
    throw "No bin\x64\Cyberpunk2077.exe under '$GameDir'. Pass the folder that holds bin\ and r6\."
}
if (Get-Process -Name 'Cyberpunk2077' -ErrorAction SilentlyContinue) {
    throw 'Close the game first: redscript compiles the scripts when the game starts.'
}

if (-not (Test-Path (Join-Path $GameDir 'red4ext\plugins\ArchiveXL'))) {
    Write-Warning 'ArchiveXL is not installed: the mod needs it for its looks, idle spots, jobs and texts.'
}
if (-not (Test-Path (Join-Path $source 'archive\pc\mod\RealNRAGE.archive'))) {
    Write-Warning 'mod\archive\pc\mod\RealNRAGE.archive is missing: run tools\pack.ps1 first.'
}

$devFolder = 'bin\x64\plugins\cyber_engine_tweaks\mods\RealNRAGE-dev'
$files = Get-ChildItem -Path $source -Recurse -File
$copied = 0
foreach ($file in $files) {
    $relative = $file.FullName.Substring($source.Path.Length).TrimStart('\', '/')
    if ($NoDev -and $relative.StartsWith($devFolder)) { continue }
    $target = Join-Path $GameDir $relative
    New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
    Copy-Item -Path $file.FullName -Destination $target -Force
    Write-Host "  $relative"
    $copied++
}
Write-Host "Copied $copied files into $GameDir"

if ($NoDev) {
    $devTarget = Join-Path $GameDir $devFolder
    if (Test-Path $devTarget) {
        Write-Warning "Developer hotkeys from an earlier deploy are still in $devTarget. Delete that folder to remove them."
    }
}

if ($Launch) {
    Start-Process -FilePath (Join-Path $GameDir 'bin\x64\Cyberpunk2077.exe') -WorkingDirectory (Join-Path $GameDir 'bin\x64')
}
