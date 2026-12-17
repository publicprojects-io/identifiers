cmake_minimum_required(VERSION 3.16)

project(mexico_clave_unica_de_registro_de_poblacion
  VERSION 0.1.1
  DESCRIPTION "Validate the Unique Population Registry Code (CURP) of Mexico"
  HOMEPAGE_URL "https://github.com/publicprojects-io/mexico-clave-unica-de-registro-de-poblacion/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::mexico_clave_unica_de_registro_de_poblacion to get the include path and C++17.
add_library(mexico_clave_unica_de_registro_de_poblacion INTERFACE)
add_library(publicprojects::mexico_clave_unica_de_registro_de_poblacion ALIAS mexico_clave_unica_de_registro_de_poblacion)
target_include_directories(mexico_clave_unica_de_registro_de_poblacion INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(mexico_clave_unica_de_registro_de_poblacion INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(mexico_clave_unica_de_registro_de_poblacion CONFIG REQUIRED) provides publicprojects::mexico_clave_unica_de_registro_de_poblacion.
install(TARGETS mexico_clave_unica_de_registro_de_poblacion EXPORT mexico_clave_unica_de_registro_de_poblacion-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT mexico_clave_unica_de_registro_de_poblacion-targets
  FILE mexico_clave_unica_de_registro_de_poblacionConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/mexico_clave_unica_de_registro_de_poblacion)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_mexico_clave_unica_de_registro_de_poblacion tests/test_mexico_clave_unica_de_registro_de_poblacion.cpp tests/second_unit.cpp)
    target_link_libraries(test_mexico_clave_unica_de_registro_de_poblacion PRIVATE publicprojects::mexico_clave_unica_de_registro_de_poblacion)
    set_target_properties(test_mexico_clave_unica_de_registro_de_poblacion PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_mexico_clave_unica_de_registro_de_poblacion PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_mexico_clave_unica_de_registro_de_poblacion PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_mexico_clave_unica_de_registro_de_poblacion COMMAND test_mexico_clave_unica_de_registro_de_poblacion)
  endif()
endif()
