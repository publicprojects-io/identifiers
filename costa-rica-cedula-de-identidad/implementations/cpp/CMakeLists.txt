cmake_minimum_required(VERSION 3.16)

project(costa_rica_cedula_de_identidad
  VERSION 0.1.1
  DESCRIPTION "Validate the Identity Card Number of Costa Rica"
  HOMEPAGE_URL "https://github.com/publicprojects-io/costa-rica-cedula-de-identidad/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::costa_rica_cedula_de_identidad to get the include path and C++17.
add_library(costa_rica_cedula_de_identidad INTERFACE)
add_library(publicprojects::costa_rica_cedula_de_identidad ALIAS costa_rica_cedula_de_identidad)
target_include_directories(costa_rica_cedula_de_identidad INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(costa_rica_cedula_de_identidad INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(costa_rica_cedula_de_identidad CONFIG REQUIRED) provides publicprojects::costa_rica_cedula_de_identidad.
install(TARGETS costa_rica_cedula_de_identidad EXPORT costa_rica_cedula_de_identidad-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT costa_rica_cedula_de_identidad-targets
  FILE costa_rica_cedula_de_identidadConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/costa_rica_cedula_de_identidad)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_costa_rica_cedula_de_identidad tests/test_costa_rica_cedula_de_identidad.cpp tests/second_unit.cpp)
    target_link_libraries(test_costa_rica_cedula_de_identidad PRIVATE publicprojects::costa_rica_cedula_de_identidad)
    set_target_properties(test_costa_rica_cedula_de_identidad PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_costa_rica_cedula_de_identidad PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_costa_rica_cedula_de_identidad PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_costa_rica_cedula_de_identidad COMMAND test_costa_rica_cedula_de_identidad)
  endif()
endif()
