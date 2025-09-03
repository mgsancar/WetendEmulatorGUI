#!/usr/bin/env bash
set -Eeuo pipefail

# Script'in bulunduğu klasör (paketi nereye taşırsan taşı doğru yolu bulur)
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"

ENV_FILE="$SCRIPT_DIR/env/mas-common.env"
APP_BIN="$SCRIPT_DIR/WetendEmulatorGUI"   # ikili adını gerekirse değiştir
LOG_DIR="$SCRIPT_DIR/log"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/gui_$(date +%Y%m%dT%H%M%S).log"

echo "$(date) - start_gui.sh invoked" >> "$LOG_FILE"

# 1) Env dosyasını (göreceli yollu) yükle
if [[ -f "$ENV_FILE" ]]; then
  set -a
  # shellcheck disable=SC1090
  source "$ENV_FILE"
  set +a
else
  echo "WARN: Env file not found: $ENV_FILE" | tee -a "$LOG_FILE"
fi

# 2) Göreceli yolları mutlaklaştır ve kritik Qt değişkenlerini tamamla
# Not: mas-common.env içeriğini değiştirmene gerek yok.
LIBS_PATH="${LIBS_PATH:-deps/lib/x86_64-linux-gnu}"
QT_BASE_PATH="${QT_BASE_PATH:-deps/qt}"

# Mutlaklaştır
LIBS_PATH_ABS="$SCRIPT_DIR/${LIBS_PATH#./}"
QT_BASE_PATH_ABS="$SCRIPT_DIR/${QT_BASE_PATH#./}"

QT_LIBS="$QT_BASE_PATH_ABS/lib"
QT_PLUGIN_PATH="${QT_PLUGIN_PATH:-$QT_BASE_PATH_ABS/plugins}"
QML2_IMPORT_PATH="${QML2_IMPORT_PATH:-$QT_BASE_PATH_ABS/qml}"

# Qt platform plugin’leri bazı sistemlerde QT_QPA_PLATFORM_PLUGIN_PATH ister
QT_QPA_PLATFORM_PLUGIN_PATH="$QT_BASE_PATH_ABS/plugins/platforms"

# LD_LIBRARY_PATH’i toparla (eski değer varsa koru)
export LD_LIBRARY_PATH="$QT_LIBS:$LIBS_PATH_ABS:${LD_LIBRARY_PATH:-}"

# Export et
export LIBS_PATH="$LIBS_PATH_ABS"
export QT_BASE_PATH="$QT_BASE_PATH_ABS"
export QT_LIBS
export QT_PLUGIN_PATH
export QT_QPA_PLATFORM_PLUGIN_PATH
export QML2_IMPORT_PATH

# Tanı amaçlı snapshot
{
  echo "SCRIPT_DIR=$SCRIPT_DIR"
  echo "APP_BIN=$APP_BIN"
  echo "LIBS_PATH=$LIBS_PATH"
  echo "QT_BASE_PATH=$QT_BASE_PATH"
  echo "QT_LIBS=$QT_LIBS"
  echo "QT_PLUGIN_PATH=$QT_PLUGIN_PATH"
  echo "QT_QPA_PLATFORM_PLUGIN_PATH=$QT_QPA_PLATFORM_PLUGIN_PATH"
  echo "QML2_IMPORT_PATH=$QML2_IMPORT_PATH"
  echo "LD_LIBRARY_PATH=$LD_LIBRARY_PATH"
} >> "$LOG_FILE"

# GUI oturumları için genelde gerekir
export DISPLAY="${DISPLAY:-:0}"

# 3) İzin ve ikili kontrolü
if [[ ! -x "$APP_BIN" ]]; then
  echo "ERROR: App not found or not executable: $APP_BIN" | tee -a "$LOG_FILE"
  exit 1
fi

# 4) Çalıştır
echo "$(date) - launching app..." >> "$LOG_FILE"
exec "$APP_BIN" "$@" >>"$LOG_FILE" 2>&1
