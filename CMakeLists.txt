cmake_minimum_required(VERSION 3.16)
project(WetendEmulatorGUI VERSION 1.0 LANGUAGES C CXX)

set(CMAKE_INCLUDE_CURRENT_DIR ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTOUIC ON)

find_package(QT NAMES Qt5 Qt6 REQUIRED COMPONENTS Core)
find_package(Qt${QT_VERSION_MAJOR} REQUIRED COMPONENTS Gui)
find_package(Qt${QT_VERSION_MAJOR} OPTIONAL_COMPONENTS Widgets)

#qt_standard_project_setup()

add_executable(WetendEmulatorGUI
    mygraphicsview.cpp mygraphicsview.h
    main.cpp
    mainwindow.cpp mainwindow.h mainwindow.ui
    util/named_type.h
    resources/resources.qrc
)
target_link_libraries(WetendEmulatorGUI PRIVATE
    Qt${QT_VERSION_MAJOR}::Core
    Qt${QT_VERSION_MAJOR}::Gui
    Qt${QT_VERSION_MAJOR}::Widgets
)

add_custom_command(
  TARGET WetendEmulatorGUI POST_BUILD
  COMMAND ${CMAKE_COMMAND} -E copy_directory
          ${CMAKE_SOURCE_DIR}/script
          $<TARGET_FILE_DIR:WetendEmulatorGUI>/script
)

message(STATUS "CMAKE_INSTALL_BINDIR: ${CMAKE_INSTALL_BINDIR}")

if (NOT DEFINED APP_VERSION)
    set(APP_VERSION "v.0.0.0" CACHE STRING "Application version")
endif()

if (NOT DEFINED GIT_VERSION)
    set(GIT_VERSION "------" CACHE STRING "Git version")
endif()

message(STATUS "Application Version: ${APP_VERSION}")
message(STATUS "Git Version: ${GIT_VERSION}")

set(FULL_APP_VERSION "${APP_VERSION} - ${GIT_VERSION}" CACHE STRING "Application full version with git info")

message(STATUS "Application Full Version: ${FULL_APP_VERSION}")

target_compile_definitions(WetendEmulatorGUI PRIVATE APP_VERSION="${APP_VERSION}" FULL_APP_VERSION="${FULL_APP_VERSION}" )

# Windows icon via .rc
# if (WIN32)
#     target_sources(MyApp PRIVATE packaging/windows/app_icon.rc)
# endif()

# Install rules
# install(TARGETS WetendEmulatorGUI
#    BUNDLE DESTINATION .
#    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
# )

# Linux desktop integration (optional)
# if (UNIX AND NOT APPLE)
#     # Install a desktop file and an icon to hicolor theme
#     install(FILES packaging/linux/myapp.desktop DESTINATION share/applications)
#     install(FILES assets/icons/app.png DESTINATION share/icons/hicolor/64x64/apps RENAME myapp.png)
# endif()

#qt_generate_deploy_app_script(
#    TARGET LayOut
#    FILENAME_VARIABLE deploy_script
#    NO_UNSUPPORTED_PLATFORM_ERROR
#)
#install(SCRIPT ${deploy_script})
