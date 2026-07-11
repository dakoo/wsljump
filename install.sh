#!/usr/bin/env bash

set -e

################################################################################
# Jump Directory Bootstrap Installer
#
# Downloads the repository to a temporary directory, runs setup_jump.sh,
# then removes the temporary directory. Nothing is left on disk except the
# generated helper scripts (see setup_jump.sh).
################################################################################

REPO_TARBALL="https://github.com/dakoo/wsljump/archive/refs/heads/main.tar.gz"

TMP_DIR="$(mktemp -d)"

cleanup() {
    rm -rf "$TMP_DIR"
}
trap cleanup EXIT

echo "Downloading wsljump..."

if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$REPO_TARBALL" | tar -xz -C "$TMP_DIR" --strip-components=1
elif command -v wget >/dev/null 2>&1; then
    wget -qO- "$REPO_TARBALL" | tar -xz -C "$TMP_DIR" --strip-components=1
else
    echo "ERROR: Neither curl nor wget was found. Please install one and try again."
    exit 1
fi

"$TMP_DIR/setup_jump.sh"
