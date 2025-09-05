#!/usr/bin/env bash
set -euo pipefail

APP_NAME="WetendEmulatorGUI"
BUILD_DIR="build/Desktop_Qt_5_12_8_GCC_13-Release"
# Çıktı klasörü (dağıtacağın taşınabilir klasör)
DIST_DIR="dist/${APP_NAME}-linux-portable"

# Qt ve diğer bağımlılıkların senin projendeki yeri
DEPS_ROOT="packaging/linux/deps"            # sende var
DEPS_QT="${DEPS_ROOT}/qt"                   # lib, plugins, qml burada
DEPS_LIB="${DEPS_ROOT}/lib/x86_64-linux-gnu" # 3rd party .so’lar burada (sende var)

# Kaynak ikon ve .desktop (ikon yoksa assets/icons içine koy)
ICON_PNG="assets/icons/app.png"
DESKTOP_OUT="${DIST_DIR}/share/applications/${APP_NAME}.desktop"

echo "==> Building (Release)…"
cmake -S . -B "build/Desktop_Qt_5_12_8_GCC_13-Release" -DCMAKE_BUILD_TYPE=Release
cmake --build "build/Desktop_Qt_5_12_8_GCC_13-Release" -j

echo "==> Staging portable folder: ${DIST_DIR}"
rm -rf "${DIST_DIR}"
mkdir -p "${DIST_DIR}"/{bin,share/applications,share/icons/hicolor/64x64/apps,env}

# 1) İkili dosyayı kopyala
cp "${BUILD_DIR}/${APP_NAME}" "${DIST_DIR}/bin/${APP_NAME}"

# 2) Qt, plugin ve QML bağımlılıklarını koy
#    (senin zaten topladığın dizinler)
mkdir -p "${DIST_DIR}/env/qt" "${DIST_DIR}/env/lib/x86_64-linux-gnu"
cp -a "${DEPS_QT}"/* "${DIST_DIR}/env/qt/"
cp -a "${DEPS_LIB}/"*.so* "${DIST_DIR}/env/lib/x86_64-linux-gnu/" || true

# 3) İkon ve .desktop
if [ -f "${ICON_PNG}" ]; then
  cp "${ICON_PNG}" "${DIST_DIR}/share/icons/hicolor/64x64/apps/${APP_NAME}.png"
fi

cat > "${DESKTOP_OUT}" <<EOF
[Desktop Entry]
Type=Application
Name=${APP_NAME}
Comment=${APP_NAME}
Exec=\${PWD}/run.sh
Icon=${APP_NAME}
Terminal=false
Categories=Utility;Qt;
EOF

# 4) Çalıştırma script’i (ortam değişkenlerini ayarlayan)
cat > "${DIST_DIR}/run.sh" <<'EOF'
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
EOF
chmod +x "${DIST_DIR}/run.sh"

# 5) Kolay başlatma için symlink
ln -sf ./run.sh "${DIST_DIR}/${APP_NAME}"

# 6) Arşivle
mkdir -p dist
tar -C dist -czf "dist/${APP_NAME}-linux-portable.tar.gz" "$(basename "${DIST_DIR}")"

echo "==> Done:"
echo " - Portable folder : ${DIST_DIR}"
echo " - Tarball         : dist/${APP_NAME}-linux-portable.tar.gz"

