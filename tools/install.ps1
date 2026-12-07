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

function Ask-GameDir {
    Write-Host ''
    Write-Host 'Where is Cyberpunk 2077 installed?' -ForegroundColor Cyan
    Write-Host 'You need the game folder: the one that contains the folders "bin" and "r6".'
    Write-Host 'How to get its address:'
    Write-Host '  1. Open File Explorer and browse to that folder (in Steam: right-click the game >'
    Write-Host '     Manage > Browse local files).'
    Write-Host '  2. Click once in the address bar at the top so the path turns into text.'
    Write-Host '  3. Right-click it and choose "Copy address as text" (or press Ctrl+C).'
    Write-Host '  4. Come back here, right-click in this window to paste, and press Enter.'
    Write-Host ''
    while ($true) {
        $answer = (Read-Host 'Game folder').Trim().Trim('"').TrimEnd('\')
        if (-not $answer) { Write-Host 'Nothing entered. Try again, or close this window to cancel.'; continue }
        if (Test-GameDir $answer) { return $answer }
        Write-Host "That folder doesn't look right: '$answer' has no bin\x64\Cyberpunk2077.exe in it." -ForegroundColor Yellow
        Write-Host 'Make sure you copied the folder that holds "bin" and "r6", not a folder inside it.'
    }
}

function Check-Requirements([string]$dir) {
    $checks = @(
        @{ Name = 'RED4ext';   Path = 'bin\x64\winmm.dll' },
        @{ Name = 'redscript'; Path = 'engine\tools\scc.exe' },
        @{ Name = 'Codeware';  Path = 'red4ext\plugins\Codeware' },
        @{ Name = 'TweakXL';   Path = 'red4ext\plugins\TweakXL' },
        @{ Name = 'ArchiveXL'; Path = 'red4ext\plugins\ArchiveXL' }
    )
    $missing = @($checks | Where-Object { -not (Test-Path (Join-Path $dir $_.Path)) })
    if ($missing.Count -eq 0) { Write-Host 'Requirements look installed (RED4ext, redscript, Codeware, TweakXL, ArchiveXL).'; return $true }
    Write-Host ''
    Write-Host 'These requirements were not found in that game folder:' -ForegroundColor Yellow
    foreach ($m in $missing) { Write-Host "  - $($m.Name)" }
    Write-Host 'Without them the mod will not work (this check can be wrong if you installed them elsewhere).'
    Write-Host "Requirements list: $repoUrl#requirements"
    return (Ask 'Install anyway?')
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

    # 1. Ask for the game folder (nothing is assumed; a folder you gave before is only offered back)
    Write-Host 'RealNRAGE installer'
    if (-not $GameDir -and $state -and (Test-GameDir $state.GameDir)) {
        Write-Host "Last time you installed to: $($state.GameDir)"
        if (Ask 'Use the same game folder again?') { $GameDir = $state.GameDir }
    }
    if (-not $GameDir) { $GameDir = Ask-GameDir }
    $GameDir = $GameDir.Trim('"').TrimEnd('\')
    if (-not (Test-GameDir $GameDir)) { throw "No bin\x64\Cyberpunk2077.exe under '$GameDir'." }
    Write-Host "Game folder: $GameDir"

    if (Get-Process -Name 'Cyberpunk2077' -ErrorAction SilentlyContinue) {
        throw 'Close the game first: the mod is compiled when the game starts.'
    }

    # 2. Uninstall
    if ($Uninstall) {
        if (-not (Ask 'Remove RealNRAGE from this game folder? (your saves are not touched)')) { Wait-AndExit 0 }
        foreach ($rel in 'r6\scripts\RealNRAGE', 'r6\tweaks\RealNRAGE', 'archive\pc\mod\RealNRAGE.archive', 'archive\pc\mod\RealNRAGE.archive.xl', 'bin\x64\plugins\cyber_engine_tweaks\mods\RealNRAGE-dev') {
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
        Write-Host 'Requirements: RED4ext, redscript 0.5.32 (not 1.0.x), Codeware, TweakXL, ArchiveXL.'
        if (-not (Check-Requirements $GameDir)) { Write-Host 'Skipped. Nothing was changed.'; Wait-AndExit 0 }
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
