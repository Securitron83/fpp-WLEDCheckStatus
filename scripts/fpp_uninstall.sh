#!/bin/bash
set -e
# fpp-WLEDCheckStatus uninstall script.
# The plugin's .so is loaded by fppd, so ask FPP to restart fppd at a safe
# moment to unload it.
( set +u; source "${FPPDIR:-/opt/fpp}/scripts/common" && setSetting restartFlag 1 ) || true
exit 0
