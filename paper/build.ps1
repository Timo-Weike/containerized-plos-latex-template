[CmdletBinding()]
param(
    [switch]$Clean,
    [switch]$Rebuild
)

$ErrorActionPreference = 'Stop'

$Image = 'localhost/paper-latex:latest'
$PaperDir = $PSScriptRoot
$ContainerDir = Join-Path $PaperDir 'container'
$Dockerfile = Join-Path $ContainerDir 'Dockerfile'

function Invoke-PodmanRequired {
    param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Arguments)

    podman @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "Podman command failed with exit code $LASTEXITCODE. Arguments: $Arguments"
    }
}

if (-not (Get-Command podman -ErrorAction SilentlyContinue)) {
    throw 'Podman is not available in PATH. Run .\paper\win-setup.ps1 first.'
}

Invoke-PodmanRequired info --format '{{.Host.OS}}' *> $null

$resolvedPaperDir = (Resolve-Path $PaperDir).Path

# Build the image if it is missing or a rebuild was requested
podman image exists $Image
$imageExists = ($LASTEXITCODE -eq 0)

if ($Rebuild -or -not $imageExists) {
    if (-not (Test-Path $Dockerfile)) {
        throw "Dockerfile not found: $Dockerfile"
    }
    Write-Host "Building image $Image..."
    Invoke-PodmanRequired build --tag $Image --file $Dockerfile $ContainerDir
}

if ($Clean) {
    Write-Host 'Cleaning paper build files...'
    Invoke-PodmanRequired run --rm --volume "${resolvedPaperDir}:/work" --workdir /work $Image make clean
    exit 0
}

Write-Host "Building paper with $Image..."
Invoke-PodmanRequired run --rm --volume "${resolvedPaperDir}:/work" --workdir /work $Image make

$pdfPath = Join-Path $resolvedPaperDir 'paper.pdf'
if (-not (Test-Path $pdfPath)) {
    throw 'The build completed, but paper.pdf was not produced.'
}

Write-Host "Built $pdfPath"