cmake_minimum_required(VERSION 3.16)

project(cymru_rhif_y_gwasanaeth_iechyd_gwladol
  VERSION 0.1.0
  DESCRIPTION "Validate the National Health Service (NHS) Number of Wales"
  HOMEPAGE_URL "https://github.com/publicprojects-io/cymru-rhif-y-gwasanaeth-iechyd-gwladol/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::cymru_rhif_y_gwasanaeth_iechyd_gwladol to get the include path and C++17.
add_library(cymru_rhif_y_gwasanaeth_iechyd_gwladol INTERFACE)
add_library(publicprojects::cymru_rhif_y_gwasanaeth_iechyd_gwladol ALIAS cymru_rhif_y_gwasanaeth_iechyd_gwladol)
target_include_directories(cymru_rhif_y_gwasanaeth_iechyd_gwladol INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(cymru_rhif_y_gwasanaeth_iechyd_gwladol INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(cymru_rhif_y_gwasanaeth_iechyd_gwladol CONFIG REQUIRED) provides publicprojects::cymru_rhif_y_gwasanaeth_iechyd_gwladol.
install(TARGETS cymru_rhif_y_gwasanaeth_iechyd_gwladol EXPORT cymru_rhif_y_gwasanaeth_iechyd_gwladol-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT cymru_rhif_y_gwasanaeth_iechyd_gwladol-targets
  FILE cymru_rhif_y_gwasanaeth_iechyd_gwladolConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/cymru_rhif_y_gwasanaeth_iechyd_gwladol)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_cymru_rhif_y_gwasanaeth_iechyd_gwladol tests/test_cymru_rhif_y_gwasanaeth_iechyd_gwladol.cpp tests/second_unit.cpp)
    target_link_libraries(test_cymru_rhif_y_gwasanaeth_iechyd_gwladol PRIVATE publicprojects::cymru_rhif_y_gwasanaeth_iechyd_gwladol)
    set_target_properties(test_cymru_rhif_y_gwasanaeth_iechyd_gwladol PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_cymru_rhif_y_gwasanaeth_iechyd_gwladol PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_cymru_rhif_y_gwasanaeth_iechyd_gwladol PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_cymru_rhif_y_gwasanaeth_iechyd_gwladol COMMAND test_cymru_rhif_y_gwasanaeth_iechyd_gwladol)
  endif()
endif()
