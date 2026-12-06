<#
.SYNOPSIS
  One-step installer and updater for RealNRAGE. No Git needed.

.DESCRIPTION
  Finds the game folder, downloads the mod from GitHub and copies it in.
  Run it again later: if GitHub has a newer version it shows a link to what changed
  and asks before installing anything. Nothing is installed without a Y from you.

.EXAMPLE
  .\tools\install.ps1
  .\tools\install.ps1 -GameDir "D:\Games\Cyberpunk 2077"
  .\tools\install.ps1 -Uninstall
#>
param(
    [string]$GameDir,
    [switch]$Dev,        # also install the developer CET hotkeys
    [switch]$Uninstall,
    [switch]$Yes         # skip the questions (not recommended)
)

$ErrorActionPreference = 'Stop'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}

$repo     = 'jayenh/Cyberpunk-2077-RealNRAGE'
$repoUrl  = "https://github.com/$repo"
$stateDir = Join-Path $env:LOCALAPPDATA 'RealNRAGE'
$stateFile = Join-Path $stateDir 'installed.json'
$headers  = @{ 'User-Agent' = 'RealNRAGE-installer' }

function Ask([string]$question) {
    if ($Yes) { return $true }
    $a = Read-Host "$question [Y/N]"
    return ($a -match '^(y|yes)$')
}

function Test-GameDir([string]$dir) {
    return ($dir -and (Test-Path (Join-Path $dir 'bin\x64\Cyberpunk2077.exe')))
}

function Find-GameDir {
    $found = @()
    $steamRoots = @()
    foreach ($key in 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam', 'HKLM:\SOFTWARE\Valve\Steam', 'HKCU:\Software\Valve\Steam') {
        try {
            $p = (Get-ItemProperty $key -ErrorAction Stop)
            if ($p.InstallPath) { $steamRoots += $p.InstallPath }
            if ($p.SteamPath)   { $steamRoots += $p.SteamPath }
        } catch {}
    }
    foreach ($root in ($steamRoots | Select-Object -Unique)) {
        $found += (Join-Path $root 'steamapps\common\Cyberpunk 2077')
        $vdf = Join-Path $root 'steamapps\libraryfolders.vdf'
        if (Test-Path $vdf) {
            foreach ($line in Get-Content $vdf) {
                if ($line -match '"path"\s+"([^"]+)"') {
                    $found += (Join-Path ($Matches[1] -replace '\\\\', '\') 'steamapps\common\Cyberpunk 2077')
                }
            }
        }
    }
    foreach ($letter in 'C', 'D', 'E', 'F', 'G') {
        $found += "${letter}:\Program Files (x86)\Steam\steamapps\common\Cyberpunk 2077"
        $found += "${letter}:\SteamLibrary\steamapps\common\Cyberpunk 2077"
        $found += "${letter}:\Program Files (x86)\GOG Galaxy\Games\Cyberpunk 2077"
        $found += "${letter}:\GOG Games\Cyberpunk 2077"
        $found += "${letter}:\Program Files\Epic Games\Cyberpunk2077"
    }
    return ($found | Where-Object { Test-GameDir $_ } | Select-Object -Unique)
}

function Save-State($dir, $sha) {
    New-Item -ItemType Directory -Force -Path $stateDir | Out-Null
    @{ GameDir = $dir; Sha = $sha } | ConvertTo-Json | Set-Content -Path $stateFile -Encoding UTF8
}

function Read-State {
    if (Test-Path $stateFile) {
        try { return (Get-Content $stateFile -Raw | ConvertFrom-Json) } catch {}
    }
    return $null
}

function Wait-AndExit($code) {
    Write-Host ''
    if (-not $Yes) { Read-Host 'Press Enter to close' | Out-Null }
    exit $code
}

try {
    $state = Read-State

    # 1. Find the game folder
    if (-not $GameDir -and $state -and (Test-GameDir $state.GameDir)) { $GameDir = $state.GameDir }
    if (-not $GameDir) {
        $candidates = @(Find-GameDir)
        if ($candidates.Count -eq 1) {
            $GameDir = $candidates[0]
        } elseif ($candidates.Count -gt 1) {
            Write-Host 'More than one Cyberpunk 2077 folder found:'
            for ($i = 0; $i -lt $candidates.Count; $i++) { Write-Host "  [$($i + 1)] $($candidates[$i])" }
            $n = [int](Read-Host 'Which number?')
            $GameDir = $candidates[$n - 1]
        } else {
            $GameDir = Read-Host 'Could not find the game. Paste the folder that contains "bin" and "r6"'
        }
    }
    $GameDir = $GameDir.Trim('"').TrimEnd('\')
    if (-not (Test-GameDir $GameDir)) { throw "No bin\x64\Cyberpunk2077.exe under '$GameDir'." }
    Write-Host "Game folder: $GameDir"

    if (Get-Process -Name 'Cyberpunk2077' -ErrorAction SilentlyContinue) {
        throw 'Close the game first: the mod is compiled when the game starts.'
    }

    # 2. Uninstall
    if ($Uninstall) {
        if (-not (Ask 'Remove RealNRAGE from this game folder? (your saves are not touched)')) { Wait-AndExit 0 }
        foreach ($rel in 'r6\scripts\RealNRAGE', 'r6\tweaks\RealNRAGE', 'bin\x64\plugins\cyber_engine_tweaks\mods\RealNRAGE-dev') {
            $p = Join-Path $GameDir $rel
            if (Test-Path $p) { Remove-Item -Recurse -Force $p; Write-Host "  removed $rel" }
        }
        if (Test-Path $stateFile) { Remove-Item -Force $stateFile }
        Write-Host 'Uninstalled.'
        Wait-AndExit 0
    }

    # 3. What is the newest version on GitHub?
    Write-Host 'Checking GitHub for the newest version...'
    $latest = Invoke-RestMethod -Uri "https://api.github.com/repos/$repo/commits/main" -Headers $headers
    $newSha = $latest.sha
    $short  = $newSha.Substring(0, 7)
    $installedSha = $null
    if ($state -and $state.GameDir -eq $GameDir) { $installedSha = $state.Sha }
    $modInstalled = Test-Path (Join-Path $GameDir 'r6\scripts\RealNRAGE')

    if ($installedSha -eq $newSha -and $modInstalled) {
        Write-Host "RealNRAGE is up to date (version $short). Nothing to do."
        Wait-AndExit 0
    }

    # 4. Show what will happen and ask
    if ($installedSha -and $modInstalled) {
        $old = $installedSha.Substring(0, 7)
        Write-Host ''
        Write-Host "An update is available: $old -> $short"
        Write-Host 'See exactly what changed before you agree:'
        Write-Host "  $repoUrl/compare/$installedSha...$newSha"
        Write-Host "  Change list: $repoUrl/blob/main/CHANGELOG.md"
        if (-not (Ask 'Install this update?')) { Write-Host 'Skipped. Nothing was changed.'; Wait-AndExit 0 }
    } else {
        Write-Host ''
        Write-Host "This installs RealNRAGE (version $short) into the game folder above."
        Write-Host 'The code you are about to install is public, you can read it here:'
        Write-Host "  $repoUrl/tree/$newSha"
        Write-Host 'Requirements (RED4ext, redscript 0.5.32, Codeware, TweakXL) must already be installed.'
        if (-not (Ask 'Install now?')) { Write-Host 'Skipped. Nothing was changed.'; Wait-AndExit 0 }
    }

    # 5. Download exactly the version that was shown (pinned to its commit)
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ("RealNRAGE-" + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Force -Path $tmp | Out-Null
    $zip = Join-Path $tmp 'mod.zip'
    Write-Host 'Downloading...'
    Invoke-WebRequest -Uri "$repoUrl/archive/$newSha.zip" -OutFile $zip -Headers $headers -UseBasicParsing
    Expand-Archive -Path $zip -DestinationPath $tmp -Force
    $source = Get-ChildItem -Path $tmp -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'mod') } | Select-Object -First 1
    if (-not $source) { throw 'The download did not contain a mod folder.' }
    $modRoot = Join-Path $source.FullName 'mod'

    # 6. Install: replace the mod's own folders so files removed in a newer version do not linger
    foreach ($rel in 'r6\scripts\RealNRAGE', 'r6\tweaks\RealNRAGE') {
        $p = Join-Path $GameDir $rel
        if (Test-Path $p) { Remove-Item -Recurse -Force $p }
    }
    $devFolder = 'bin\x64\plugins\cyber_engine_tweaks\mods\RealNRAGE-dev'
    $copied = 0
    foreach ($file in Get-ChildItem -Path $modRoot -Recurse -File) {
        $relative = $file.FullName.Substring($modRoot.Length).TrimStart('\', '/')
        if (-not $Dev -and $relative.StartsWith($devFolder)) { continue }
        $target = Join-Path $GameDir $relative
        New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
        Copy-Item -Path $file.FullName -Destination $target -Force
        $copied++
    }
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
    Save-State $GameDir $newSha

    Write-Host ''
    Write-Host "Installed version $short ($copied files)."
    Write-Host 'Start the game and load a save. The first launch compiles the scripts, so it takes a little longer.'
    Write-Host "Problems? Look at <game>\r6\logs\redscript_rCURRENT.log and report them at $repoUrl/issues"
    Wait-AndExit 0
}
catch {
    Write-Host ''
    Write-Host "Install failed: $($_.Exception.Message)" -ForegroundColor Red
    Wait-AndExit 1
}
