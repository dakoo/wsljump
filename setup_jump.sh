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

read -rp "Windows username: " WINUSER
read -rp "Windows Terminal Ubuntu profile name: " WT_PROFILE

echo

################################################################################
# Paths
################################################################################

WSL_INSTALL_DIR="$HOME/.jump"

WSL_SCRIPT="$WSL_INSTALL_DIR/d_jump.sh"

WIN_HOME="/mnt/c/Users/$WINUSER"

MAPFILE="$WIN_HOME/.dmap"

PS_DIR="$WIN_HOME/Documents/PowerShell"

PS_PROFILE="$PS_DIR/Microsoft.PowerShell_profile.ps1"

PS_JUMP="$PS_DIR/jump.ps1"

################################################################################
# Create directories
################################################################################

mkdir -p "$WSL_INSTALL_DIR"
mkdir -p "$PS_DIR"

################################################################################
# Generate WSL script
################################################################################

sed \
    -e "s/__WINDOWS_USER__/$WINUSER/g" \
    -e "s/__WT_PROFILE__/$WT_PROFILE/g" \
    "$TEMPLATE_DIR/d_jump.sh.template" \
    > "$WSL_SCRIPT"

chmod +x "$WSL_SCRIPT"

################################################################################
# Generate PowerShell jump.ps1
################################################################################

sed \
    -e "s/__WINDOWS_USER__/$WINUSER/g" \
    -e "s/__WT_PROFILE__/$WT_PROFILE/g" \
    "$TEMPLATE_DIR/jump.ps1.template" \
    > "$PS_JUMP"

################################################################################
# Ensure PowerShell profile exists
################################################################################

touch "$PS_PROFILE"

IMPORT_LINE='. "$HOME\Documents\PowerShell\jump.ps1"'

if ! grep -Fxq "$IMPORT_LINE" "$PS_PROFILE"; then
    echo "" >> "$PS_PROFILE"
    echo "# Jump Directory" >> "$PS_PROFILE"
    echo "$IMPORT_LINE" >> "$PS_PROFILE"
fi

################################################################################
# Ensure bashrc sources script
################################################################################

SOURCE_LINE='source ~/.jump/d_jump.sh'

touch "$HOME/.bashrc"

if ! grep -Fxq "$SOURCE_LINE" "$HOME/.bashrc"; then
    echo "" >> "$HOME/.bashrc"
    echo "# Jump Directory" >> "$HOME/.bashrc"
    echo "$SOURCE_LINE" >> "$HOME/.bashrc"
fi

################################################################################
# Reset alias database
################################################################################

echo
echo "Initializing alias database..."

rm -f "$MAPFILE"
touch "$MAPFILE"

################################################################################
# Verify installation
################################################################################

echo
echo "Verifying installation..."

[[ -f "$WSL_SCRIPT" ]] || {
    echo "ERROR: WSL script not found."
    exit 1
}

[[ -f "$PS_JUMP" ]] || {
    echo "ERROR: jump.ps1 not found."
    exit 1
}

[[ -f "$PS_PROFILE" ]] || {
    echo "ERROR: PowerShell profile not found."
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
echo "  • WSL"
echo "  • PowerShell"
echo
echo "Then test:"
echo
echo "  d + test"
echo "  d"
echo "  d test"
echo
