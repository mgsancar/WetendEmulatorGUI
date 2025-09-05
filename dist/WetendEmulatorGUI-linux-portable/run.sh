#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

export QT_BASE_PATH="${HERE}/env/qt"
export QT_LIBS="${QT_BASE_PATH}/lib"
export QT_PLUGIN_PATH="${QT_BASE_PATH}/plugins"
export QML2_IMPORT_PATH="${QT_BASE_PATH}/qml"
export LD_LIBRARY_PATH="${QT_LIBS}:${HERE}/env/lib/x86_64-linux-gnu:${LD_LIBRARY_PATH-}"

# XCB sorunları için bazen gerekli olabiliyor:
# export QT_DEBUG_PLUGINS=1

exec "${HERE}/bin/WetendEmulatorGUI" "$@"
