param(
    [string]$CommandName = "ag",
    [string]$InstallDir = ""
)

$ErrorActionPreference = "Stop"

# Validate command name (letters, numbers, hyphen, underscore only)
if ($CommandName -notmatch '^[A-Za-z0-9_-]+$') {
    Write-Error "Invalid command name '$CommandName'. Use only letters, numbers, hyphens, or underscores."
    exit 1
}

function Find-AntigravityDir {
    param([string]$RequestedDir)

    if (-not [string]::IsNullOrWhiteSpace($RequestedDir)) {
        return $RequestedDir.TrimEnd('\')
    }

    $candidates = @(
        (Join-Path $env:LOCALAPPDATA "Programs\Antigravity IDE"),
        (Join-Path $env:ProgramFiles "Antigravity IDE")
    )

    if (${env:ProgramFiles(x86)}) {
        $candidates += (Join-Path ${env:ProgramFiles(x86)} "Antigravity IDE")
    }

    foreach ($dir in $candidates) {
        if ((Test-Path (Join-Path $dir "Antigravity IDE.exe")) -and (Test-Path (Join-Path $dir "bin\antigravity-ide.cmd"))) {
            return $dir
        }
    }

    $cli = Get-Command "antigravity-ide.cmd" -ErrorAction SilentlyContinue
    if (-not $cli) {
        $cli = Get-Command "antigravity-ide" -ErrorAction SilentlyContinue
    }
    if ($cli -and $cli.Source) {
        $binPath = Split-Path -Parent $cli.Source
        $rootPath = Split-Path -Parent $binPath
        if (Test-Path (Join-Path $rootPath "Antigravity IDE.exe")) {
            return $rootPath
        }
    }

    return $null
}

$appDir = Find-AntigravityDir -RequestedDir $InstallDir
if (-not $appDir) {
    Write-Error "Could not find Google Antigravity IDE. Pass -InstallDir 'C:\path\to\Antigravity IDE' and try again."
    exit 1
}

$ideExe = Join-Path $appDir "Antigravity IDE.exe"
$binDir = Join-Path $appDir "bin"
$origCmd = Join-Path $binDir "antigravity-ide.cmd"

if (-not (Test-Path $ideExe)) {
    Write-Error "Missing '$ideExe'. Check your Antigravity IDE installation."
    exit 1
}
if (-not (Test-Path $origCmd)) {
    Write-Error "Missing '$origCmd'. Check your Antigravity IDE installation."
    exit 1
}

Write-Host ""
Write-Host "Antigravity IDE Shortcut Setup" -ForegroundColor Cyan
Write-Host "------------------------------" -ForegroundColor Cyan
Write-Host "Command name : $CommandName"
Write-Host "Install dir  : $appDir"
Write-Host ""

# Warn if an unrelated command with the same name already exists on PATH
$existingCmds = @(Get-Command $CommandName -All -ErrorAction SilentlyContinue | Where-Object {
    $_.Source -and ($_.Source -notlike "$binDir\*")
})
if ($existingCmds.Count -gt 0) {
    Write-Warning "Another '$CommandName' command already exists on PATH:"
    foreach ($c in $existingCmds) {
        Write-Warning "  $($c.Source)"
    }
    Write-Warning "Consider re-running with a different name, for example: .\install.ps1 -CommandName agy"
    Write-Host ""
}

# 1. Create terminal wrapper script (<CommandName>.cmd) in Antigravity's bin folder
$wrapperPath = Join-Path $binDir "$CommandName.cmd"
$wrapperContent = "@echo off`r`nREM antigravity-folder-launcher`r`ncall `"%~dp0antigravity-ide.cmd`" %*`r`n"
Set-Content -Path $wrapperPath -Value $wrapperContent -Encoding ASCII -NoNewline
Write-Host "[OK] Created terminal wrapper: $wrapperPath" -ForegroundColor Green

# Warn if an older custom <CommandName>.exe sits inside bin\ (it would shadow <CommandName>.cmd in terminals)
$shadowExe = Join-Path $binDir "$CommandName.exe"
if (Test-Path $shadowExe) {
    Write-Warning "Found '$shadowExe' inside the bin folder. It will take priority over '$CommandName.cmd' in terminals and may block CLI flags like --version."
}

# 2. Ensure Antigravity's bin folder is on the current user's PATH
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
$pathEntries = @()
if ($userPath) {
    $pathEntries = $userPath -split ';' | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' }
}
$alreadyOnPath = $false
foreach ($entry in $pathEntries) {
    if ($entry.TrimEnd('\') -ieq $binDir.TrimEnd('\')) {
        $alreadyOnPath = $true
        break
    }
}

if (-not $alreadyOnPath) {
    $newUserPath = if ($pathEntries.Count -gt 0) { ($pathEntries + $binDir) -join ';' } else { $binDir }
    [Environment]::SetEnvironmentVariable("Path", $newUserPath, "User")
    Write-Host "[OK] Added bin folder to User PATH: $binDir" -ForegroundColor Green
    Write-Host "     (Open a new terminal window for PATH changes to take effect.)"
} else {
    Write-Host "[OK] Bin folder is already on User PATH: $binDir" -ForegroundColor Green
}

# 3. Register HKCU App Paths entry pointing directly to Antigravity IDE.exe (same method as VS Code's code.exe)
$regKeyPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\App Paths\$CommandName.exe"
if (-not (Test-Path $regKeyPath)) {
    New-Item -Path $regKeyPath -Force | Out-Null
}
Set-ItemProperty -Path $regKeyPath -Name "(Default)" -Value $ideExe
if (Get-ItemProperty -Path $regKeyPath -Name "Path" -ErrorAction SilentlyContinue) {
    Remove-ItemProperty -Path $regKeyPath -Name "Path" -ErrorAction SilentlyContinue
}
Write-Host "[OK] Registered File Explorer App Path: $CommandName.exe -> $ideExe" -ForegroundColor Green

Write-Host ""
Write-Host "Done! Try it now:" -ForegroundColor Cyan
Write-Host "  File Explorer : Open any folder, press Alt + D, type '$CommandName .' and press Enter"
Write-Host "  CMD/PowerShell: Inside any folder, type '$CommandName .' and press Enter"
Write-Host "  Win + R       : Type '$CommandName C:\path\to\folder' and press Enter"
Write-Host ""
