# Qt + CMake + Cross‑Platform Icons (Starter)

This is a minimal example showing how to set an application window icon via Qt resources, and how to package platform‑specific icons for Windows/macOS/Linux.

## Build (Qt6 or Qt5)

```bash
# In-tree or out-of-tree build
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j
```

Run:
```bash
./build/MyApp
```

If you're using Qt5/Qt6 from a non-system prefix, remember to set the usual env vars (e.g., `LD_LIBRARY_PATH`, `QT_PLUGIN_PATH`, `QML2_IMPORT_PATH`), or run from a Qt-enabled shell.

## Windows

- `packaging/windows/app_icon.rc` embeds `app.ico` into the executable.
- Build with MinGW or MSVC; CMake will add the resource to the target automatically on Windows.

## macOS

- `packaging/macos/app.icns` is included in the app bundle via `MACOSX_BUNDLE` and `MACOSX_BUNDLE_ICON_FILE` properties.

## Linux Desktop Entry (Optional)

On `cmake --install` the project installs:
- a desktop file to `share/applications`
- an icon to `share/icons/hicolor/64x64/apps/myapp.png`

You may need to refresh the icon cache on some distros:
```bash
gtk-update-icon-cache ~/.local/share/icons/hicolor || true
```

## Runtime Window Icon

The app sets the window icon from Qt resources:
```cpp
app.setWindowIcon(QIcon(":/icons/app.png"));
```

You can replace the icon PNGs in `assets/icons/` with your own artwork.
