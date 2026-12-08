# Creating the PDF

The paper is built inside `blang/latex:ctanbasic` using Podman.

## One-time setup

From the repository root, open PowerShell and run:

```powershell
.\paper\setup.ps1
```

The script checks for Podman, installs it with `winget` when available, starts or initializes the Podman machine on Windows, and pulls the container image.

## Standalone build

From the repository root, run:

```powershell
.\paper\build.ps1
```

The resulting PDF is written to `paper/paper.pdf`. To remove generated auxiliary files, run:

```powershell
.\paper\build.ps1 -Clean
```

## VS Code / LaTeX Workshop

1. Install the recommended **LaTeX Workshop** extension.
2. Open the repository root in VS Code.
3. Run **LaTeX Workshop: Build LaTeX project** or save a TeX file.

The workspace configuration uses the same `paper/build.ps1` container build for LaTeX Workshop. The clean command uses `-Clean` and removes auxiliary files through the container as well.

The build does not require a host LaTeX installation.