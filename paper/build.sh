#!/usr/bin/env bash
set -Eeuo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if ! command -v pwsh >/dev/null 2>&1; then
    printf 'PowerShell (pwsh) is not available in PATH. Run paper/setup.sh first.\n' >&2
    exit 1
fi

exec pwsh -NoLogo -NoProfile -File "${script_dir}/build.ps1" "$@"
