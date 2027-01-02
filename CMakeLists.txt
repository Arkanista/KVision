cmake_minimum_required(VERSION 3.14)

set(VER_MAJ 3)
set(VER_MIN 4)
set(VER_PAT 6)
if(NOT DEFINED VER_REL)
    set(VER_REL 0)
endif()

set(APP_NAME "KVision")
set(ORG_NAME "KVision")
set(ORG_DOMAIN "kvision.org")

set(VERSION "${VER_MAJ}.${VER_MIN}.${VER_PAT}")

project(kvision VERSION ${VERSION} HOMEPAGE_URL "https://github.com/arkanista/kvision" LANGUAGES C CXX)

if(UNIX AND NOT ANDROID AND CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT)
    set(CMAKE_INSTALL_PREFIX "/usr" CACHE PATH "Install prefix" FORCE)
endif()

include(GNUInstallDirs)

if(WIN32)
    add_compile_definitions(NOMINMAX WIN32_LEAN_AND_MEAN)
    add_compile_options(
        $<$<COMPILE_LANGUAGE:C,CXX>:/FIwindows.h>
        $<$<COMPILE_LANGUAGE:C,CXX>:/Zc:__cplusplus>
    )
endif()

if(DEFINED VER_REL AND ${VER_REL} GREATER 0)
    set(VERSION "${VERSION}-${VER_REL}")
endif()

if(DEFINED REL_STATUS AND NOT "${REL_STATUS}" STREQUAL "")
    set(VERSION "${VERSION}-${REL_STATUS}")
else()
    # Auto-detect exact git tag (or CI tag ref) so pre-release/beta/rc/custom builds
    # always display their exact label in the About tab, window titles, logs, and --version.
    set(_KVISION_EXACT_TAG "")
    execute_process(
        COMMAND git -C ${CMAKE_SOURCE_DIR} describe --tags --exact-match HEAD
        OUTPUT_VARIABLE _KVISION_EXACT_TAG
        OUTPUT_STRIP_TRAILING_WHITESPACE
        ERROR_QUIET
    )
    if("${_KVISION_EXACT_TAG}" STREQUAL "" AND DEFINED ENV{GITHUB_REF} AND DEFINED ENV{GITHUB_REF_NAME})
        if("$ENV{GITHUB_REF}" MATCHES "^refs/tags/")
            set(_KVISION_EXACT_TAG "$ENV{GITHUB_REF_NAME}")
        endif()
    endif()
    if(NOT "${_KVISION_EXACT_TAG}" STREQUAL "")
        if("${_KVISION_EXACT_TAG}" MATCHES "^v?${VER_MAJ}\\.${VER_MIN}\\.${VER_PAT}$")
            # Exact stable release tag: keep pure major.minor.patch.
        elseif("${_KVISION_EXACT_TAG}" MATCHES "^v?${VER_MAJ}\\.${VER_MIN}\\.${VER_PAT}-(.+)$")
            set(REL_STATUS "${CMAKE_MATCH_1}")
            set(VERSION "${VERSION}-${REL_STATUS}")
        else()
            set(REL_STATUS "${_KVISION_EXACT_TAG}")
            set(VERSION "${VERSION}-${REL_STATUS}")
        endif()
    endif()
endif()

### Packager and Git commit
execute_process(COMMAND git -C ${CMAKE_SOURCE_DIR} log --pretty=format:%h -n 1
    OUTPUT_VARIABLE GIT_COMMIT
    ERROR_QUIET
)

if (EXISTS "${CMAKE_SOURCE_DIR}/debian/git-build-recipe.manifest")
    set(PACKAGER "PPA")

    if ("${GIT_COMMIT}" STREQUAL "")
        file(READ "${CMAKE_SOURCE_DIR}/debian/git-build-recipe.manifest" PPA_MANIFEST)
        string(REGEX MATCH "lp:cctv-viewer git-commit:(.......)" _ ${PPA_MANIFEST})
        set(GIT_COMMIT ${CMAKE_MATCH_1})
    endif()
endif()

if(NOT DEFINED PACKAGER)
    if ("${GIT_COMMIT}" STREQUAL "")
        set(PACKAGER "SRC")
    else()
        set(PACKAGER "GIT")
    endif()
endif()

if ("${GIT_COMMIT}" STREQUAL "")
    set(GIT_COMMIT "N/A")
endif()

set(VERSION "${VERSION} ${PACKAGER}.${GIT_COMMIT} (${CMAKE_SYSTEM_PROCESSOR})")
###

add_compile_definitions(
    $<$<COMPILE_LANGUAGE:C,CXX>:APP_NAME="${APP_NAME}">
    $<$<COMPILE_LANGUAGE:C,CXX>:APP_VERSION="${VERSION}">
    $<$<COMPILE_LANGUAGE:C,CXX>:ORG_NAME="${ORG_NAME}">
    $<$<COMPILE_LANGUAGE:C,CXX>:ORG_DOMAIN="${ORG_DOMAIN}">
)

set(CMAKE_INCLUDE_CURRENT_DIR ON)

set(CMAKE_AUTOUIC ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Fix build on LP for Ubuntu 20.04
if(NOT WIN32)
SET(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -pthread")
endif()

if(CMAKE_BUILD_TYPE STREQUAL "Debug" AND NOT ANDROID)
    add_compile_options(
        -Werror
        -pedantic-errors

        -Wall
        -Wextra
        -Wpedantic

        -Wcast-align
        -Wcast-qual
        # -Wconversion
        -Wctor-dtor-privacy
        -Wduplicated-branches
        -Wduplicated-cond
        -Wextra-semi
        -Wfloat-equal
        -Wlogical-op
        -Wnon-virtual-dtor
        -Wold-style-cast
        # -Woverloaded-virtual
        -Wredundant-decls
        # -Wsign-conversion
        # -Wsign-promo
    )
endif()

# Disable use of C++ API deprecated in Qt 5.15
add_compile_definitions(QT_DISABLE_DEPRECATED_BEFORE=0x050F00)

# QtCreator supports the following variables for Android, which are identical to qmake Android variables.
# Check https://doc.qt.io/qt/deployment-android.html for more information.
# They need to be set before the find_package(...) calls below.

#if(ANDROID)
#    set(ANDROID_PACKAGE_SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/android")
#    if (ANDROID_ABI STREQUAL "armeabi-v7a")
#        set(ANDROID_EXTRA_LIBS
#            ${CMAKE_CURRENT_SOURCE_DIR}/path/to/libcrypto.so
#            ${CMAKE_CURRENT_SOURCE_DIR}/path/to/libssl.so)
#    endif()
#endif()

set(QT_LINK_DEPENDENCIES Core Quick Multimedia Network Widgets)

# Linux desktops: D-Bus for keep-awake (screensaver / sleep inhibitors). Part of qtbase.
if (UNIX AND NOT APPLE AND NOT ANDROID)
    list(APPEND QT_LINK_DEPENDENCIES DBus)
    set(KVISION_HAS_DBUS ON)
endif()

if (ANDROID)
    list(APPEND QT_LINK_DEPENDENCIES Svg)

    set(ANDROID_EXTRA_LIBS
        "${CMAKE_SOURCE_DIR}/src/qmlav/3rd/FFmpeg/ffbuild/${ANDROID_ABI}/lib/libavformat.so"
        "${CMAKE_SOURCE_DIR}/src/qmlav/3rd/FFmpeg/ffbuild/${ANDROID_ABI}/lib/libavcodec.so"
        "${CMAKE_SOURCE_DIR}/src/qmlav/3rd/FFmpeg/ffbuild/${ANDROID_ABI}/lib/libavutil.so"
        "${CMAKE_SOURCE_DIR}/src/qmlav/3rd/FFmpeg/ffbuild/${ANDROID_ABI}/lib/libswscale.so"
        "${CMAKE_SOURCE_DIR}/src/qmlav/3rd/FFmpeg/ffbuild/${ANDROID_ABI}/lib/libswresample.so"
        "${CMAKE_SOURCE_DIR}/src/qmlav/3rd/FFmpeg/ffbuild/${ANDROID_ABI}/lib/libavfilter.so"
        )
else()
    if(WIN32)
        include_directories(${FFMPEG_INC})
        link_directories(${FFMPEG_LIB})
    else()
        find_package(PkgConfig REQUIRED)
        pkg_check_modules(LIBAV REQUIRED
            libavformat
            libavcodec
            libavutil
            libswscale
            libswresample
        )
        include_directories(${LIBAV_INCLUDE_DIRS})
        link_directories(${LIBAV_LIBRARY_DIRS})
    endif()
endif()

find_package(QT NAMES Qt5 COMPONENTS ${QT_LINK_DEPENDENCIES} QuickCompiler LinguistTools REQUIRED)
find_package(Qt5 5.12 COMPONENTS ${QT_LINK_DEPENDENCIES} QuickCompiler LinguistTools REQUIRED)

file(GLOB TS_FILES "${CMAKE_SOURCE_DIR}/translations/*.ts")

set_source_files_properties(${TS_FILES} PROPERTIES OUTPUT_LOCATION "${CMAKE_SOURCE_DIR}/translations")
if (${QT_VERSION_MAJOR} GREATER 5)
    qt_add_translation(QM_FILES ${TS_FILES})
else()
    qt5_add_translation(QM_FILES ${TS_FILES})
endif()


if(CMAKE_BUILD_TYPE STREQUAL "Debug")
    if (${QT_VERSION_MAJOR} GREATER 5)
        qt_add_resources(RESOURCES kvision.qrc)
    else()
        qt5_add_resources(RESOURCES kvision.qrc)
    endif()
else()
    qtquick_compiler_add_resources(RESOURCES kvision.qrc)
endif()

set(PROJ_FILES
    src/main.cpp
    src/clipboard.h
    src/singleapplication.h
    src/config.cpp src/config.h
    src/configbackup.cpp src/configbackup.h
    src/context.cpp src/context.h
    src/demomode.cpp src/demomode.h
    src/eventfilter.h src/eventfilter.cpp
    src/windowvisibilitywatcher.h src/windowvisibilitywatcher.cpp
    src/windowplacement.h src/windowplacement.cpp
    src/viewportslayoutmodel.cpp src/viewportslayoutmodel.h
    src/viewportslayoutscollectionmodel.cpp src/viewportslayoutscollectionmodel.h
    src/hikvisionmanager.cpp src/hikvisionmanager.h
    src/sdkloginguard.cpp src/sdkloginguard.h
    src/hikvisionplayer.cpp src/hikvisionplayer.h
    src/thumbnailprovider.cpp src/thumbnailprovider.h
    src/hikvisionisapi.cpp src/hikvisionisapi.h
    src/hikvisionarchiveplayer.cpp src/hikvisionarchiveplayer.h
    src/playbackscrubber.cpp src/playbackscrubber.h
    src/previewframecache.cpp src/previewframecache.h
    src/hikvisiondownloader.cpp src/hikvisiondownloader.h
    src/systemstats.cpp src/systemstats.h
    src/nvrstatusmanager.cpp src/nvrstatusmanager.h
    src/systemintegration.cpp src/systemintegration.h
    src/videodecoding.cpp src/videodecoding.h
    src/remotecontrol.cpp src/remotecontrol.h
    src/cli_control.cpp src/cli_control.h
    src/ipaccesscontrol.cpp src/ipaccesscontrol.h
    src/remoteauditlog.cpp src/remoteauditlog.h
    src/hikvisionsdkopenssl.h
    src/hikvisionsdkutils.h
    src/DownloadDialog.qml
    src/NvrStatusDialog.qml
    ${RESOURCES}
    ${TS_FILES}
    ${QM_FILES}
    )

set(QML_IMPORT_PATH "${CMAKE_SOURCE_DIR}/src/imports" CACHE STRING "Additional import path used to resolve QML modules in Qt Creator's code model")

add_subdirectory(src/qmlav)

if (UNIX AND NOT ANDROID)
    list(APPEND PROJ_FILES src/playctrl_loader.cpp)
endif()

if (ANDROID)
    add_library(kvision SHARED ${PROJ_FILES} ${QMLAV_FILES})

    target_include_directories(kvision PRIVATE "${CMAKE_SOURCE_DIR}/src/qmlav/3rd/FFmpeg/ffbuild/${ANDROID_ABI}/include")
    target_link_directories(kvision PRIVATE "${CMAKE_SOURCE_DIR}/src/qmlav/3rd/FFmpeg/ffbuild/${ANDROID_ABI}/lib")
else()
    if(WIN32)
        list(APPEND PROJ_FILES kvision.rc)
    endif()
    add_executable(kvision ${PROJ_FILES} ${QMLAV_FILES})
    if(WIN32)
        set_target_properties(kvision PROPERTIES WIN32_EXECUTABLE TRUE)
    endif()
endif()

target_include_directories(kvision PRIVATE ${QMLAV_INCLUDE})

target_compile_definitions(kvision
    PRIVATE $<$<OR:$<CONFIG:Debug>,$<CONFIG:RelWithDebInfo>>:QT_QML_DEBUG>)
if (KVISION_HAS_DBUS)
    target_compile_definitions(kvision PRIVATE KVISION_HAS_DBUS)
endif()

foreach (ITEM ${QT_LINK_DEPENDENCIES})
    target_link_libraries(kvision PRIVATE Qt${QT_VERSION_MAJOR}::${ITEM})
endforeach()
target_link_libraries(kvision PRIVATE ${QMLAV_LINK_DEPENDENCIES})
target_include_directories(kvision PRIVATE "${CMAKE_SOURCE_DIR}/src/hikvision_sdk/inc")
target_link_directories(kvision PRIVATE "${CMAKE_SOURCE_DIR}/src/hikvision_sdk/lib")
if (UNIX AND NOT ANDROID)
    # Lazy-load libPlayCtrl.so via src/playctrl_loader.cpp so headless CLI mode
    # never triggers libSuperRender.so's XOpenDisplay static constructor.
    target_link_libraries(kvision PRIVATE hcnetsdk ${CMAKE_DL_LIBS})
else()
    target_link_libraries(kvision PRIVATE hcnetsdk PlayCtrl)
endif()
# Use RPATH (not RUNPATH) so transitive deps (libAudioRender.so, libSuperRender.so) loaded
# by libPlayCtrl.so/libhcnetsdk.so can also be found via this path.
if(UNIX)
target_link_options(kvision PRIVATE 
    "LINKER:--disable-new-dtags"
    "LINKER:-rpath-link,${CMAKE_SOURCE_DIR}/src/hikvision_sdk/lib"
)
endif()
file(RELATIVE_PATH KVISION_REL_LIBDIR "${CMAKE_INSTALL_FULL_BINDIR}" "${CMAKE_INSTALL_FULL_LIBDIR}/kvision")
set_target_properties(kvision PROPERTIES
    BUILD_RPATH "\$ORIGIN/../src/hikvision_sdk/lib"
    INSTALL_RPATH "\$ORIGIN/${KVISION_REL_LIBDIR}"
    BUILD_WITH_INSTALL_RPATH FALSE
    INSTALL_RPATH_USE_LINK_PATH FALSE
)
if (NOT ANDROID)
    set_target_properties(kvision PROPERTIES OUTPUT_NAME "kvision")

    add_executable(diagnose_archive src/diagnose_archive.cpp)
    target_include_directories(diagnose_archive PRIVATE "${CMAKE_SOURCE_DIR}/src/hikvision_sdk/inc")
    target_link_directories(diagnose_archive PRIVATE "${CMAKE_SOURCE_DIR}/src/hikvision_sdk/lib")
    target_link_libraries(diagnose_archive PRIVATE hcnetsdk PlayCtrl Qt5::Widgets)
    if(UNIX)
    target_link_options(diagnose_archive PRIVATE 
        "LINKER:--disable-new-dtags"
        "LINKER:-rpath-link,${CMAKE_SOURCE_DIR}/src/hikvision_sdk/lib"
    )
    endif()
    set_target_properties(diagnose_archive PROPERTIES
        BUILD_RPATH "\$ORIGIN/../src/hikvision_sdk/lib"
    )

    add_executable(diagnose_live src/diagnose_live.cpp)
    target_include_directories(diagnose_live PRIVATE "${CMAKE_SOURCE_DIR}/src/hikvision_sdk/inc")
    target_link_directories(diagnose_live PRIVATE "${CMAKE_SOURCE_DIR}/src/hikvision_sdk/lib")
    target_link_libraries(diagnose_live PRIVATE hcnetsdk PlayCtrl Qt5::Widgets)
    if(UNIX)
    target_link_options(diagnose_live PRIVATE 
        "LINKER:--disable-new-dtags"
        "LINKER:-rpath-link,${CMAKE_SOURCE_DIR}/src/hikvision_sdk/lib"
    )
    endif()
    set_target_properties(diagnose_live PROPERTIES
        BUILD_RPATH "\$ORIGIN/../src/hikvision_sdk/lib"
    )

    add_executable(diagnose_compression src/diagnose_compression.cpp)
    target_include_directories(diagnose_compression PRIVATE "${CMAKE_SOURCE_DIR}/src/hikvision_sdk/inc")
    target_link_directories(diagnose_compression PRIVATE "${CMAKE_SOURCE_DIR}/src/hikvision_sdk/lib")
    target_link_libraries(diagnose_compression PRIVATE hcnetsdk PlayCtrl Qt5::Widgets)
    if(UNIX)
    target_link_options(diagnose_compression PRIVATE 
        "LINKER:--disable-new-dtags"
        "LINKER:-rpath-link,${CMAKE_SOURCE_DIR}/src/hikvision_sdk/lib"
    )
    endif()
    set_target_properties(diagnose_compression PROPERTIES
        BUILD_RPATH "\$ORIGIN/../src/hikvision_sdk/lib"
    )
endif()

set_directory_properties(PROPERTIES CLEAN_NO_CUSTOM true)

if (UNIX AND NOT ANDROID)
    install(TARGETS kvision DESTINATION "${CMAKE_INSTALL_BINDIR}")
    install(FILES "images/128.png" DESTINATION "${CMAKE_INSTALL_DATAROOTDIR}/icons/hicolor/128x128/apps" RENAME "kvision.png")
    install(FILES "images/256.png" DESTINATION "${CMAKE_INSTALL_DATAROOTDIR}/icons/hicolor/256x256/apps" RENAME "kvision.png")
    install(FILES "images/512.png" DESTINATION "${CMAKE_INSTALL_DATAROOTDIR}/icons/hicolor/512x512/apps" RENAME "kvision.png")
    install(FILES "images/512.png" DESTINATION "${CMAKE_INSTALL_DATAROOTDIR}/pixmaps" RENAME "kvision.png")
    install(FILES "kvision.desktop" DESTINATION "${CMAKE_INSTALL_DATAROOTDIR}/applications")
    install(DIRECTORY "src/hikvision_sdk/lib/" DESTINATION "${CMAKE_INSTALL_LIBDIR}/kvision")
endif()

option(KVISION_BUILD_TESTS "Build the unit tests in tests/" OFF)
if (KVISION_BUILD_TESTS)
    enable_testing()
    add_executable(test_scrubbing tests/test_scrubbing.cpp src/playbackscrubber.cpp src/previewframecache.cpp)
    target_include_directories(test_scrubbing PRIVATE src)
    target_link_libraries(test_scrubbing PRIVATE Qt5::Gui)
    add_test(NAME scrubbing COMMAND test_scrubbing)
    add_executable(test_sdk_login_guard tests/test_sdk_login_guard.cpp src/sdkloginguard.cpp)
    target_include_directories(test_sdk_login_guard PRIVATE src)
    target_link_libraries(test_sdk_login_guard PRIVATE Qt5::Core)
    add_test(NAME sdk_login_guard COMMAND test_sdk_login_guard)
    add_executable(test_sdk_component_path tests/test_sdk_component_path.cpp)
    target_include_directories(test_sdk_component_path PRIVATE src)
    add_test(NAME sdk_component_path COMMAND test_sdk_component_path)
    add_executable(test_session_and_utils tests/test_session_and_utils.cpp)
    target_include_directories(test_session_and_utils PRIVATE src)
    target_link_libraries(test_session_and_utils PRIVATE Qt5::Core)
    add_test(NAME session_and_utils COMMAND test_session_and_utils)
endif()
