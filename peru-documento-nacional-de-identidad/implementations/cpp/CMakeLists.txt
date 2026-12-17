cmake_minimum_required(VERSION 3.16)

project(peru_documento_nacional_de_identidad
  VERSION 0.1.0
  DESCRIPTION "Validate the National Identity Document (DNI) of Peru"
  HOMEPAGE_URL "https://github.com/publicprojects-io/peru-documento-nacional-de-identidad/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::peru_documento_nacional_de_identidad to get the include path and C++17.
add_library(peru_documento_nacional_de_identidad INTERFACE)
add_library(publicprojects::peru_documento_nacional_de_identidad ALIAS peru_documento_nacional_de_identidad)
target_include_directories(peru_documento_nacional_de_identidad INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(peru_documento_nacional_de_identidad INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(peru_documento_nacional_de_identidad CONFIG REQUIRED) provides publicprojects::peru_documento_nacional_de_identidad.
install(TARGETS peru_documento_nacional_de_identidad EXPORT peru_documento_nacional_de_identidad-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT peru_documento_nacional_de_identidad-targets
  FILE peru_documento_nacional_de_identidadConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/peru_documento_nacional_de_identidad)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_peru_documento_nacional_de_identidad tests/test_peru_documento_nacional_de_identidad.cpp tests/second_unit.cpp)
    target_link_libraries(test_peru_documento_nacional_de_identidad PRIVATE publicprojects::peru_documento_nacional_de_identidad)
    set_target_properties(test_peru_documento_nacional_de_identidad PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_peru_documento_nacional_de_identidad PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_peru_documento_nacional_de_identidad PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_peru_documento_nacional_de_identidad COMMAND test_peru_documento_nacional_de_identidad)
  endif()
endif()
