# Written by Patrick Avery - 2018
# This is a macro for installing platform dependencies during a package
# build.

# Install a .so file and its dependencies. Keep the Qt plugin rpath unchanged.
macro(InstallPlatform _file _destination _dep_destination)
  include(MacroInstallDependencies)
  InstallDependencies("${_file}" "${_dep_destination}" "${DEP_SEARCH_DIRS}")
  install(FILES "${_file}"
    DESTINATION "${_destination}"
  )
endmacro()

# Find and install QXcb and its dependencies for Linux.
# The _destination is the destination for the qxcb library.
# The _dep_destination is the destination for the qxcb dependencies.
macro(InstallQXcbPlatform _destination _dep_destination)

  # Find the plugin again on every configure; an older build may have saved another path.
  unset(_qxcb_loc CACHE)

  # Prefer the release file; LOCATION gives the file of any other configuration.
  if(TARGET "Qt${QT_VERSION_MAJOR}::QXcbIntegrationPlugin")
    get_target_property(_qxcb_loc Qt${QT_VERSION_MAJOR}::QXcbIntegrationPlugin IMPORTED_LOCATION_RELEASE)
    if(NOT _qxcb_loc)
      get_target_property(_qxcb_loc Qt${QT_VERSION_MAJOR}::QXcbIntegrationPlugin LOCATION)
    endif()
  endif()

  if(NOT EXISTS "${_qxcb_loc}")
    # Look in this Qt version's plugin folders only (never another major version):
    #   the folder Qt6 reports, then beside QtCore, then the usual system paths.
    get_target_property(_qtcore_loc Qt${QT_VERSION_MAJOR}::Core IMPORTED_LOCATION_RELEASE)
    if(NOT _qtcore_loc)
      get_target_property(_qtcore_loc Qt${QT_VERSION_MAJOR}::Core LOCATION)
    endif()
    get_filename_component(_qtcore_path "${_qtcore_loc}" DIRECTORY)
    set(_qxcb_paths "/usr/lib/${CMAKE_LIBRARY_ARCHITECTURE}/qt${QT_VERSION_MAJOR}/plugins/platforms"
                    "/usr/lib/qt${QT_VERSION_MAJOR}/plugins/platforms")
    # Some systems (eg Arch) keep Qt5 in a folder without a version number.
    if(QT_VERSION_MAJOR EQUAL 5)
      list(APPEND _qxcb_paths "/usr/lib/${CMAKE_LIBRARY_ARCHITECTURE}/qt/plugins/platforms"
                              "/usr/lib/qt/plugins/platforms")
    endif()
    find_file(_qxcb_loc "libqxcb.so"
              HINTS "${QT${QT_VERSION_MAJOR}_INSTALL_PREFIX}/${QT${QT_VERSION_MAJOR}_INSTALL_PLUGINS}/platforms"
                    "${_qtcore_path}/../plugins/platforms"
                    "${_qtcore_path}/qt${QT_VERSION_MAJOR}/plugins/platforms"
              PATHS ${_qxcb_paths})
  endif()

  if(EXISTS "${_qxcb_loc}")
    InstallPlatform("${_qxcb_loc}" "${_destination}" "${_dep_destination}")
  else()
    message(FATAL_ERROR "Unable to find QXcb library")
  endif()
endmacro()
