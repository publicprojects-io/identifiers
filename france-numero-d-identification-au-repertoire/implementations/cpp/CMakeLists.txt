cmake_minimum_required(VERSION 3.16)

project(france_numero_d_identification_au_repertoire
  VERSION 0.1.1
  DESCRIPTION "Validate the French Social Security Number (NIR) of France"
  HOMEPAGE_URL "https://github.com/publicprojects-io/france-numero-d-identification-au-repertoire/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::france_numero_d_identification_au_repertoire to get the include path and C++17.
add_library(france_numero_d_identification_au_repertoire INTERFACE)
add_library(publicprojects::france_numero_d_identification_au_repertoire ALIAS france_numero_d_identification_au_repertoire)
target_include_directories(france_numero_d_identification_au_repertoire INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(france_numero_d_identification_au_repertoire INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(france_numero_d_identification_au_repertoire CONFIG REQUIRED) provides publicprojects::france_numero_d_identification_au_repertoire.
install(TARGETS france_numero_d_identification_au_repertoire EXPORT france_numero_d_identification_au_repertoire-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT france_numero_d_identification_au_repertoire-targets
  FILE france_numero_d_identification_au_repertoireConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/france_numero_d_identification_au_repertoire)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_france_numero_d_identification_au_repertoire tests/test_france_numero_d_identification_au_repertoire.cpp tests/second_unit.cpp)
    target_link_libraries(test_france_numero_d_identification_au_repertoire PRIVATE publicprojects::france_numero_d_identification_au_repertoire)
    set_target_properties(test_france_numero_d_identification_au_repertoire PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_france_numero_d_identification_au_repertoire PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_france_numero_d_identification_au_repertoire PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_france_numero_d_identification_au_repertoire COMMAND test_france_numero_d_identification_au_repertoire)
  endif()
endif()
