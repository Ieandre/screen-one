# libmpv, the engine of the player on Windows, in place of the one that
# media_kit_libs_windows_video brings: that one dates from 2023, and its build
# repository is archived. This one is a recent LGPL build of mpv-winbuild
# (github.com/zhongfly/mpv-winbuild), fixed by its SHA-256: it changes only
# through a pull request (DECISIONS.md, point 9).
#
# mpv-winbuild keeps its builds about a month: the archive is copied in a
# release of this repository. It is read from SCREEN_ONE_LIBMPV_ARCHIVE when
# set (the CI downloads it first), else downloaded from that release.
# That release is never marked as the latest (gh release create --latest=false):
# the latest release is the app's, whose screen-one.apk the website and the
# Downloader code lead to (DECISIONS.md, point 2).
#
# media_kit_libs_windows_video and media_kit_video both use
# ${CMAKE_BINARY_DIR}/libmpv. Filled here, before the plugins, it keeps the
# former from unpacking its own, and the latter builds against these headers.

set(LIBMPV_ARCHIVE_NAME "mpv-dev-lgpl-x86_64-20261209-git-afd386480c.7z")
set(LIBMPV_SHA256 "736d547353292404a72528514cc263218c4b55b3183ac924493095ff23065d53")
set(LIBMPV_URL "https://github.com/Ieandre/screen-one/releases/download/libmpv-20261209-afd386480c/${LIBMPV_ARCHIVE_NAME}")

set(LIBMPV_DIR "${CMAKE_BINARY_DIR}/libmpv")
set(LIBMPV_STAMP "${LIBMPV_DIR}/screen_one_${LIBMPV_SHA256}")

if(NOT EXISTS "${LIBMPV_STAMP}")
  if(DEFINED ENV{SCREEN_ONE_LIBMPV_ARCHIVE})
    set(LIBMPV_ARCHIVE "$ENV{SCREEN_ONE_LIBMPV_ARCHIVE}")
  else()
    set(LIBMPV_ARCHIVE "${CMAKE_BINARY_DIR}/${LIBMPV_ARCHIVE_NAME}")
    if(NOT EXISTS "${LIBMPV_ARCHIVE}")
      message(STATUS "Downloading ${LIBMPV_ARCHIVE_NAME}")
      file(DOWNLOAD "${LIBMPV_URL}" "${LIBMPV_ARCHIVE}" STATUS LIBMPV_DOWNLOAD)
      list(GET LIBMPV_DOWNLOAD 0 LIBMPV_DOWNLOAD_CODE)
      if(NOT LIBMPV_DOWNLOAD_CODE EQUAL 0)
        file(REMOVE "${LIBMPV_ARCHIVE}")
        message(FATAL_ERROR "Could not download ${LIBMPV_ARCHIVE_NAME}: ${LIBMPV_DOWNLOAD}")
      endif()
    endif()
  endif()

  file(SHA256 "${LIBMPV_ARCHIVE}" LIBMPV_ACTUAL_SHA256)
  if(NOT LIBMPV_ACTUAL_SHA256 STREQUAL LIBMPV_SHA256)
    message(FATAL_ERROR "${LIBMPV_ARCHIVE} is not the libmpv expected: its SHA-256 differs.")
  endif()

  # The layout media_kit expects: the headers right in include/.
  set(LIBMPV_UNPACKED "${CMAKE_BINARY_DIR}/libmpv-unpacked")
  file(REMOVE_RECURSE "${LIBMPV_DIR}" "${LIBMPV_UNPACKED}")
  file(ARCHIVE_EXTRACT INPUT "${LIBMPV_ARCHIVE}" DESTINATION "${LIBMPV_UNPACKED}")
  file(GLOB LIBMPV_HEADERS "${LIBMPV_UNPACKED}/include/mpv/*.h")
  file(COPY ${LIBMPV_HEADERS} DESTINATION "${LIBMPV_DIR}/include")
  file(COPY "${LIBMPV_UNPACKED}/libmpv-2.dll" "${LIBMPV_UNPACKED}/libmpv.dll.a"
    DESTINATION "${LIBMPV_DIR}")
  file(REMOVE_RECURSE "${LIBMPV_UNPACKED}")
  file(TOUCH "${LIBMPV_STAMP}")
endif()
