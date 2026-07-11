#!/usr/bin/env bash

set -e

################################################################################
# Jump Directory Installer
################################################################################

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="$SCRIPT_DIR/templates"

echo
echo "========================================"
echo " Jump Directory Installer"
echo "========================================"
echo

################################################################################
# Escape a value for safe use as a sed replacement
################################################################################

sed_escape_replacement() {
    printf '%s' "$1" | sed -e 's/[\&]/\\&/g'
}

################################################################################
# Detect Windows paths via PowerShell
################################################################################

echo "Detecting Windows environment..."

if ! command -v powershell.exe >/dev/null 2>&1; then
    echo "ERROR: powershell.exe not found. Is WSL interop enabled?"
    exit 1
fi

WIN_PROFILE_RAW=$(powershell.exe -NoProfile -Command '$PROFILE' | tr -d '\r')
WIN_PROFILE_DIR_RAW=$(powershell.exe -NoProfile -Command 'Split-Path $PROFILE -Parent' | tr -d '\r')
WIN_HOME_RAW=$(powershell.exe -NoProfile -Command '$env:USERPROFILE' | tr -d '\r')

if [ -z "$WIN_PROFILE_RAW" ] || [ -z "$WIN_HOME_RAW" ]; then
    echo "ERROR: Could not detect Windows PowerShell profile or home directory."
    exit 1
fi

echo "  PowerShell profile: $WIN_PROFILE_RAW"
echo "  Windows home:       $WIN_HOME_RAW"
echo

if [ -n "$WSL_DISTRO_NAME" ]; then
    read -rp "Windows Terminal Ubuntu profile name [$WSL_DISTRO_NAME]: " WT_PROFILE
    WT_PROFILE="${WT_PROFILE:-$WSL_DISTRO_NAME}"
else
    read -rp "Windows Terminal Ubuntu profile name: " WT_PROFILE
fi

echo

################################################################################
# Paths
#
# The Windows-side profile directory is not always reachable for direct
# read/write from WSL (e.g. a Documents folder redirected to a Parallels
# shared folder). Windows-side files are therefore staged locally in WSL
# and handed off to powershell.exe, which writes them using native
# Windows I/O instead of the WSL/Windows filesystem bridge.
################################################################################

WSL_INSTALL_DIR="$HOME/.jump"

WSL_SCRIPT="$WSL_INSTALL_DIR/d_jump.sh"

STAGE_DIR="$WSL_INSTALL_DIR/.stage"

STAGED_JUMP="$STAGE_DIR/jump.ps1"

INSTALL_HELPER="$STAGE_DIR/install_helper.ps1"

WIN_HOME="$(wslpath -u "$WIN_HOME_RAW")"

PS_JUMP_WIN="$WIN_PROFILE_DIR_RAW\\jump.ps1"

MAPFILE="$WIN_HOME/.dmap"

MAPFILE_WIN="$WIN_HOME_RAW\\.dmap"

HISTFILE="$WIN_HOME/.dhist"

HISTFILE_WIN="$WIN_HOME_RAW\\.dhist"

################################################################################
# Create directories
################################################################################

mkdir -p "$WSL_INSTALL_DIR"
mkdir -p "$STAGE_DIR"

################################################################################
# Generate WSL script
################################################################################

sed \
    -e "s#__DMAP_PATH__#$(sed_escape_replacement "$MAPFILE")#g" \
    -e "s#__DHIST_PATH__#$(sed_escape_replacement "$HISTFILE")#g" \
    -e "s#__WT_PROFILE__#$(sed_escape_replacement "$WT_PROFILE")#g" \
    "$TEMPLATE_DIR/d_jump.sh.template" \
    > "$WSL_SCRIPT"

chmod +x "$WSL_SCRIPT"

################################################################################
# Stage PowerShell jump.ps1
################################################################################

sed \
    -e "s#__DMAP_PATH__#$(sed_escape_replacement "$MAPFILE_WIN")#g" \
    -e "s#__DHIST_PATH__#$(sed_escape_replacement "$HISTFILE_WIN")#g" \
    -e "s#__WT_PROFILE__#$(sed_escape_replacement "$WT_PROFILE")#g" \
    "$TEMPLATE_DIR/jump.ps1.template" \
    > "$STAGED_JUMP"

################################################################################
# Write the PowerShell install helper
#
# Copies the staged jump.ps1 into place and adds the profile import line,
# using native Windows I/O so it works regardless of whether /mnt/c can
# reach the destination directory.
################################################################################

cat > "$INSTALL_HELPER" <<'PS_EOF'
param(
    [string]$SourceJump,
    [string]$DestJump,
    [string]$ProfilePath
)

$destDir = Split-Path $DestJump -Parent

if (!(Test-Path -LiteralPath $destDir)) {
    New-Item -ItemType Directory -Path $destDir -Force | Out-Null
}

Copy-Item -LiteralPath $SourceJump -Destination $DestJump -Force

if (!(Test-Path -LiteralPath $ProfilePath)) {
    New-Item -ItemType File -Path $ProfilePath -Force | Out-Null
}

$importLine = ". `"$DestJump`""

$existing = Get-Content -Raw -LiteralPath $ProfilePath -ErrorAction SilentlyContinue

if (-not $existing -or -not $existing.Contains($importLine)) {
    Add-Content -LiteralPath $ProfilePath -Value ""
    Add-Content -LiteralPath $ProfilePath -Value "# Jump Directory"
    Add-Content -LiteralPath $ProfilePath -Value $importLine
}

if ((Test-Path -LiteralPath $DestJump) -and (Test-Path -LiteralPath $ProfilePath)) {
    Write-Output "OK"
} else {
    Write-Output "FAILED"
}
PS_EOF

STAGED_JUMP_UNC="$(wslpath -w "$STAGED_JUMP")"
INSTALL_HELPER_UNC="$(wslpath -w "$INSTALL_HELPER")"

PS_INSTALL_RESULT=$(powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$INSTALL_HELPER_UNC" \
    -SourceJump "$STAGED_JUMP_UNC" \
    -DestJump "$PS_JUMP_WIN" \
    -ProfilePath "$WIN_PROFILE_RAW" | tr -d '\r')

if [ "$PS_INSTALL_RESULT" != "OK" ]; then
    echo "ERROR: Failed to install jump.ps1 or update the PowerShell profile."
    exit 1
fi

################################################################################
# Ensure bashrc and zshrc source script
#
# d_jump.sh.template is bash/zsh-compatible, so both rc files are wired up
# the same way regardless of which shell is currently in use.
################################################################################

SOURCE_LINE='source ~/.jump/d_jump.sh'

for RC_FILE in "$HOME/.bashrc" "$HOME/.zshrc"; do

    touch "$RC_FILE"

    if ! grep -Fxq "$SOURCE_LINE" "$RC_FILE"; then
        echo "" >> "$RC_FILE"
        echo "# Jump Directory" >> "$RC_FILE"
        echo "$SOURCE_LINE" >> "$RC_FILE"
    fi

done

################################################################################
# Reset alias database
################################################################################

echo
echo "Initializing alias database..."

rm -f "$MAPFILE"
touch "$MAPFILE"

################################################################################
# Reset history file
################################################################################

rm -f "$HISTFILE"
touch "$HISTFILE"

################################################################################
# Verify installation
################################################################################

echo
echo "Verifying installation..."

[[ -f "$WSL_SCRIPT" ]] || {
    echo "ERROR: WSL script not found."
    exit 1
}

[[ -f "$MAPFILE" ]] || {
    echo "ERROR: .dmap not found."
    exit 1
}

################################################################################
# Finish
################################################################################

echo
echo "========================================"
echo " Installation completed successfully."
echo "========================================"
echo
echo "Restart:"
echo "  • WSL       (or just run: source ~/.bashrc / source ~/.zshrc)"
echo "  • PowerShell"
echo
echo "Then test:"
echo
echo "  d + test"
echo "  d"
echo "  d test"
echo
