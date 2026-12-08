# Creating the PDF

The paper is built inside a custome container based on `docker.io/dockershelf/latex:extras-stable` using Podman.

## One-time setup

On Windows, from the repository root, run:

```powershell
.\paper\win-setup.ps1
```

The script checks for Podman, installs it with `winget` when available, and starts or initializes the Podman machine on Windows.

On Ubuntu or Debian with Bash, or on macOS with Homebrew, run:

```bash
bash paper/setup.sh
```

This installs Podman and PowerShell if needed. On macOS, it also initializes and starts the Podman machine.

## Source files and PLOS submission

The title, abstract, author summary, acknowledgments, and global document
structure remain in `paper.tex`. Customize the main-body section sequence in
`paper/sections/main-matter.tex` to match the paper; section text is in the
referenced child files under `paper/sections/`. A normal build also generates
`paper-submission.tex`, a flattened single-file version for PLOS submission.
The flattened source is created with `latexpand`; use it instead of `paper.tex`
when submitting the manuscript source to PLOS.

For tables wider than the text column, use `ploswideTable` in the section file:
pass the caption, table notes, and label as arguments, then put the table body
in a regular `tabular` environment. The helper applies the template's bold
caption, label, flush-left notes, width, and centering.

## Standalone build

From the repository root on Windows:

```powershell
.\paper\build.ps1
```

The resulting PDF is written to `paper/paper.pdf`. To remove generated auxiliary files, run:

```powershell
.\paper\build.ps1 -Clean
```

On Linux or macOS, use the Bash wrapper, which forwards options to `build.ps1`:

```bash
bash paper/build.sh
bash paper/build.sh -Clean
```

Add `-Rebuild` to rebuild the container image before compiling, for example
`bash paper/build.sh -Rebuild`.

GitHub Actions also builds the PDF on pushes and pull requests that change files
under `paper/`, and on manual workflow dispatch. Download the `paper-pdf`
artifact for the PDF and `paper-submission-source` artifact for the flattened
PLOS submission file. The workflow runs `paper/build.ps1` on Ubuntu, where
Podman and PowerShell are preinstalled.

## VS Code / LaTeX Workshop

1. Install the recommended **LaTeX Workshop** extension.
2. Open the repository root in VS Code.
3. Run **LaTeX Workshop: Build LaTeX project** or save a TeX file.

The workspace configuration uses the same `paper/build.ps1` container build for LaTeX Workshop. The clean command uses `-Clean` and removes auxiliary files through the container as well.

The build does not require a host LaTeX installation.