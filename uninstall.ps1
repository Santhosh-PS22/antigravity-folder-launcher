param(
    [string]$CommandName = "ag",
    [string]$InstallDir = ""
)

$ErrorActionPreference = "Stop"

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
        if (Test-Path (Join-Path $dir "Antigravity IDE.exe")) {
            return $dir
        }
    }

    $cli = Get-Command "antigravity-ide.cmd" -ErrorAction SilentlyContinue
    if ($cli -and $cli.Source) {
        return Split-Path -Parent (Split-Path -Parent $cli.Source)
    }

    return $null
}

Write-Host ""
Write-Host "Antigravity IDE Shortcut Uninstall" -ForegroundColor Cyan
Write-Host "----------------------------------" -ForegroundColor Cyan

# 1. Remove App Paths registry entry only if it points to Antigravity IDE
$regKeyPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\App Paths\$CommandName.exe"
if (Test-Path $regKeyPath) {
    $currentTarget = (Get-ItemProperty -Path $regKeyPath -ErrorAction SilentlyContinue).'(default)'
    if ($currentTarget -and ($currentTarget -like "*Antigravity IDE*")) {
        Remove-Item -Path $regKeyPath -Force
        Write-Host "[OK] Removed App Paths registry entry for '$CommandName.exe'." -ForegroundColor Green
    } else {
        Write-Warning "Skipped registry key '$regKeyPath' because it points to another app: $currentTarget"
    }
} else {
    Write-Host "[--] No App Paths registry entry found for '$CommandName.exe'."
}

# 2. Remove terminal wrapper only if it matches this tool's wrapper
$appDir = Find-AntigravityDir -RequestedDir $InstallDir
if ($appDir) {
    $wrapperPath = Join-Path $appDir "bin\$CommandName.cmd"
    if (Test-Path $wrapperPath) {
        $content = Get-Content -Path $wrapperPath -Raw -ErrorAction SilentlyContinue
        if ($content -and ($content -like "*antigravity-ide.cmd*")) {
            Remove-Item -Path $wrapperPath -Force
            Write-Host "[OK] Removed terminal wrapper: $wrapperPath" -ForegroundColor Green
        } else {
            Write-Warning "Skipped '$wrapperPath' because it does not appear to be an Antigravity shortcut wrapper."
        }
    } else {
        Write-Host "[--] No terminal wrapper found at: $wrapperPath"
    }
} else {
    Write-Host "[--] Antigravity IDE folder not found; skipped wrapper removal."
}

Write-Host ""
Write-Host "Note: Antigravity's bin folder was left on your User PATH so 'antigravity-ide' keeps working."
Write-Host ""
