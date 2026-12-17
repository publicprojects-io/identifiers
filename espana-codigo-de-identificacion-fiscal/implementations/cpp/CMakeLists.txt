cmake_minimum_required(VERSION 3.16)

project(espana_codigo_de_identificacion_fiscal
  VERSION 0.1.1
  DESCRIPTION "Validate the Tax Identification Number of Spain"
  HOMEPAGE_URL "https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::espana_codigo_de_identificacion_fiscal to get the include path and C++17.
add_library(espana_codigo_de_identificacion_fiscal INTERFACE)
add_library(publicprojects::espana_codigo_de_identificacion_fiscal ALIAS espana_codigo_de_identificacion_fiscal)
target_include_directories(espana_codigo_de_identificacion_fiscal INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(espana_codigo_de_identificacion_fiscal INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(espana_codigo_de_identificacion_fiscal CONFIG REQUIRED) provides publicprojects::espana_codigo_de_identificacion_fiscal.
install(TARGETS espana_codigo_de_identificacion_fiscal EXPORT espana_codigo_de_identificacion_fiscal-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT espana_codigo_de_identificacion_fiscal-targets
  FILE espana_codigo_de_identificacion_fiscalConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/espana_codigo_de_identificacion_fiscal)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_espana_codigo_de_identificacion_fiscal tests/test_espana_codigo_de_identificacion_fiscal.cpp tests/second_unit.cpp)
    target_link_libraries(test_espana_codigo_de_identificacion_fiscal PRIVATE publicprojects::espana_codigo_de_identificacion_fiscal)
    set_target_properties(test_espana_codigo_de_identificacion_fiscal PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_espana_codigo_de_identificacion_fiscal PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_espana_codigo_de_identificacion_fiscal PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_espana_codigo_de_identificacion_fiscal COMMAND test_espana_codigo_de_identificacion_fiscal)
  endif()
endif()
