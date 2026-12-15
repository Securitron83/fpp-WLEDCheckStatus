#!/bin/bash
# fpp-WLEDCheckStatus install script.
# Called by FPP when the plugin is installed or updated.
# Compiles the C++ plugin .so against the installed FPP source.

set -e

PLUGIN_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PLUGIN_NAME="fpp-WLEDCheckStatus"
SONAME="lib${PLUGIN_NAME}.so"

# Locate FPP source (prefer /opt/fpp/src, fall back to $FPPDIR/src)
if [ -d /opt/fpp/src ]; then
    FPP_SRC=/opt/fpp/src
elif [ -n "$FPPDIR" ] && [ -d "$FPPDIR/src" ]; then
    FPP_SRC="$FPPDIR/src"
else
    echo "ERROR: Cannot find FPP source directory. Set FPPDIR or install FPP to /opt/fpp."
    exit 1
fi

echo "fpp-WLEDCheckStatus: Installing build dependencies..."
apt-get install -y --no-install-recommends \
    g++ \
    make \
    libjsoncpp-dev \
    libcurl4-openssl-dev

echo "fpp-WLEDCheckStatus: Building C++ plugin (FPP_SRC=${FPP_SRC})..."
cd "${PLUGIN_DIR}"
make FPP_SRC="${FPP_SRC}" clean
if ! make FPP_SRC="${FPP_SRC}" -j"$(nproc)"; then
    # A parallel build can run a small board out of memory and crash the
    # compiler; try once more, one file at a time.
    echo "Build failed; retrying one file at a time..."
    make FPP_SRC="${FPP_SRC}" -j1
fi

echo "fpp-WLEDCheckStatus: Install complete."
# Ask FPP to restart fppd at a safe moment so the new commands load.
( set +u; source "${FPPDIR:-/opt/fpp}/scripts/common" && setSetting restartFlag 1 ) || true
echo "  Restart fppd when FPP asks, so the new commands appear."
echo "  Add 'WLED - Ensure Power On' as the first entry in your show playlist."
