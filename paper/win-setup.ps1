[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

function Test-Podman {
    return $null -ne (Get-Command podman -ErrorAction SilentlyContinue)
}

if (-not (Test-Podman)) {
    Write-Host 'Podman is not available in PATH.'

    $winget = Get-Command winget -ErrorAction SilentlyContinue
    if ($winget) {
        Write-Host 'Installing Podman with winget...'
        winget install --id RedHat.Podman -e --source winget
        if ($LASTEXITCODE -ne 0) { throw 'Podman installation failed.' }

        $podmanPaths = @(
            "$env:LOCALAPPDATA\Microsoft\WinGet\Links\podman.exe",
            "$env:ProgramFiles\RedHat\Podman\podman.exe"
        )
        foreach ($path in $podmanPaths) {
            if (Test-Path $path) {
                $env:Path = "${env:Path};$(Split-Path $path)"
                break
            }
        }
    } else {
        throw 'Podman is not installed and winget is unavailable. Install Podman Desktop or the Podman CLI, then run this script again.'
    }

    if (-not (Test-Podman)) {
        throw 'Podman was installed but is not available in PATH. Restart PowerShell, then run this script again.'
    }
}

# Podman machines exist only on hosts that require a Linux VM (notably Windows).
$machineSupport = $true
$machineList = @(& podman machine list --format '{{.Name}}' 2>$null)
if ($LASTEXITCODE -ne 0) {
    $machineSupport = $false
}

if ($machineSupport) {
    if (-not $machineList) {
        Write-Host 'Initializing Podman machine...'
        podman machine init
        if ($LASTEXITCODE -ne 0) { throw 'Podman machine initialization failed.' }
    }

    $machineRunning = podman machine list --format '{{.Running}}' | Select-String -Quiet 'true'
    if (-not $machineRunning) {
        Write-Host 'Starting Podman machine...'
        podman machine start
        if ($LASTEXITCODE -ne 0) { throw 'Podman machine startup failed.' }
    }
}

Write-Host 'Podman setup is complete.'
Write-Host 'Build the paper with: .\paper\build.ps1'
