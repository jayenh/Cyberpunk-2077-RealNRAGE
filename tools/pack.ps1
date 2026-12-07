<#
.SYNOPSIS
  Builds the mod's asset archive: mod\archive\pc\mod\RealNRAGE.archive and RealNRAGE.archive.xl (needs ArchiveXL in game).

.DESCRIPTION
  1. tools\assets\build.py writes the asset sources (WolvenKit JSON) into build\json and the .archive.xl into build\.
  2. The WolvenKit CLI converts each JSON into its game file (build\raw) and packs build\raw into an .archive.
  3. Both files are copied into mod\archive\pc\mod\, where deploy.ps1 and the installer pick them up.
  Runs on a Windows PC with the WolvenKit CLI (9.1.x); the cloud cannot run it. The built .archive is committed with
  the source change that produced it, because players install straight from the repository ZIP.

.EXAMPLE
  .\tools\pack.ps1 -WolvenKit "D:\Games\Cyberpunk 2077\_RealNRAGE_tools\WolvenKitCLI\WolvenKit.CLI.exe" -GameDir "D:\Games\Cyberpunk 2077"
#>
param(
    [string]$WolvenKit = $env:RN_WOLVENKIT,
    [string]$GameDir = $env:RN_GAMEDIR
)

$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..' | Resolve-Path
$build = Join-Path $root 'build'
if (-not $WolvenKit -and $GameDir) { $WolvenKit = Join-Path $GameDir '_RealNRAGE_tools\WolvenKitCLI\WolvenKit.CLI.exe' }
if (-not $WolvenKit -or -not (Test-Path $WolvenKit)) { throw 'Pass -WolvenKit <path to WolvenKit.CLI.exe> (or set RN_WOLVENKIT).' }

foreach ($d in 'json', 'raw', 'out', 'game') {
    $p = Join-Path $build $d
    if (Test-Path $p) { Remove-Item $p -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $p | Out-Null
}

& python (Join-Path $PSScriptRoot 'assets\build.py') $GameDir $WolvenKit
if ($LASTEXITCODE -ne 0) { throw 'tools\assets\build.py failed.' }

$json = Join-Path $build 'json'
$raw = Join-Path $build 'raw'
$files = @(Get-ChildItem $json -Recurse -File -Filter *.json)
if ($files.Count -eq 0) { Write-Host 'No assets to pack yet.'; return }
foreach ($f in $files) {
    $rel = Split-Path $f.FullName.Substring($json.Length + 1)
    $outDir = Join-Path $raw $rel
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
    & $WolvenKit convert d $f.FullName -o $outDir | Out-Null
    $made = Join-Path $outDir ([IO.Path]::GetFileNameWithoutExtension($f.Name))
    if (-not (Test-Path $made)) { throw "WolvenKit did not convert $($f.FullName)" }
}

& $WolvenKit pack $raw -o (Join-Path $build 'out') | Out-Null
$packed = Join-Path $build 'out\raw.archive'
if (-not (Test-Path $packed)) { throw 'WolvenKit did not pack the archive.' }

$dest = Join-Path $root 'mod\archive\pc\mod'
New-Item -ItemType Directory -Force -Path $dest | Out-Null
Copy-Item $packed (Join-Path $dest 'RealNRAGE.archive') -Force
Copy-Item (Join-Path $build 'RealNRAGE.archive.xl') (Join-Path $dest 'RealNRAGE.archive.xl') -Force
Write-Host "Packed $($files.Count) files into mod\archive\pc\mod\RealNRAGE.archive"
