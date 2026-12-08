#!/usr/bin/env bash
set -Eeuo pipefail

fail() {
    printf '%s\n' "$1" >&2
    exit 1
}

run_as_root() {
    if [[ "$EUID" -eq 0 ]]; then
        "$@"
    elif command -v sudo >/dev/null 2>&1; then
        sudo "$@"
    else
        fail 'Root privileges are required; install sudo or run this script as root.'
    fi
}

install_linux() {
    [[ -r /etc/os-release ]] || fail 'Cannot identify this Linux distribution.'
    # shellcheck disable=SC1091
    . /etc/os-release

    case "${ID:-}" in
        ubuntu|debian) ;;
        *) fail "This script supports Ubuntu and Debian, not ${PRETTY_NAME:-this distribution}." ;;
    esac

    command -v apt-get >/dev/null 2>&1 || fail 'apt-get is required on Ubuntu and Debian.'

    local packages=()
    command -v podman >/dev/null 2>&1 || packages+=(podman)
    if ! command -v pwsh >/dev/null 2>&1; then
        packages+=(ca-certificates curl)
    fi

    if ((${#packages[@]})); then
        run_as_root apt-get update
        run_as_root apt-get install --yes "${packages[@]}"
    fi

    if ! command -v pwsh >/dev/null 2>&1; then
        local repo_package
        repo_package="$(mktemp --suffix=.deb)"
        trap 'rm -f "$repo_package"' EXIT
        curl --fail --silent --show-error --location \
            "https://packages.microsoft.com/config/${ID}/${VERSION_ID}/packages-microsoft-prod.deb" \
            --output "$repo_package"
        run_as_root dpkg --install "$repo_package"
        run_as_root apt-get update
        run_as_root apt-get install --yes powershell
    fi
}

install_macos() {
    local packages=()
    command -v podman >/dev/null 2>&1 || packages+=(podman)
    command -v pwsh >/dev/null 2>&1 || packages+=(powershell)

    if ((${#packages[@]})); then
        command -v brew >/dev/null 2>&1 || fail 'Homebrew is required to install Podman and PowerShell on macOS.'
        for package in "${packages[@]}"; do
            if [[ "$package" == powershell ]]; then
                brew install --cask powershell
            else
                brew install "$package"
            fi
        done
    fi

    local machine_names
    machine_names="$(podman machine list --format '{{.Name}}')"
    if [[ -z "$machine_names" ]]; then
        printf 'Initializing Podman machine...\n'
        podman machine init
    fi

    if ! podman machine list --format '{{.Running}}' | grep --quiet --ignore-case '^true$'; then
        printf 'Starting Podman machine...\n'
        podman machine start
    fi
}

case "$(uname -s)" in
    Linux)
        install_linux
        ;;
    Darwin)
        install_macos
        ;;
    *)
        fail 'This Bash setup script supports Linux (Ubuntu/Debian) and macOS. On Windows, use win-setup.ps1.'
        ;;
esac

command -v podman >/dev/null 2>&1 || fail 'Podman installation did not make podman available in PATH.'
command -v pwsh >/dev/null 2>&1 || fail 'PowerShell installation did not make pwsh available in PATH.'
podman info --format '{{.Host.OS}}' >/dev/null

printf 'Podman and PowerShell setup is complete.\n'
printf 'Build the paper with: pwsh -NoProfile -File paper/build.ps1\n'
