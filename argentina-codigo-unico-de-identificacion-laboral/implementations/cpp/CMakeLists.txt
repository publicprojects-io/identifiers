cmake_minimum_required(VERSION 3.16)

project(argentina_codigo_unico_de_identificacion_laboral
  VERSION 0.1.0
  DESCRIPTION "Validate the Unique Labour Identification Code (CUIL) of Argentina"
  HOMEPAGE_URL "https://github.com/publicprojects-io/argentina-codigo-unico-de-identificacion-laboral/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::argentina_codigo_unico_de_identificacion_laboral to get the include path and C++17.
add_library(argentina_codigo_unico_de_identificacion_laboral INTERFACE)
add_library(publicprojects::argentina_codigo_unico_de_identificacion_laboral ALIAS argentina_codigo_unico_de_identificacion_laboral)
target_include_directories(argentina_codigo_unico_de_identificacion_laboral INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(argentina_codigo_unico_de_identificacion_laboral INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(argentina_codigo_unico_de_identificacion_laboral CONFIG REQUIRED) provides publicprojects::argentina_codigo_unico_de_identificacion_laboral.
install(TARGETS argentina_codigo_unico_de_identificacion_laboral EXPORT argentina_codigo_unico_de_identificacion_laboral-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT argentina_codigo_unico_de_identificacion_laboral-targets
  FILE argentina_codigo_unico_de_identificacion_laboralConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/argentina_codigo_unico_de_identificacion_laboral)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_argentina_codigo_unico_de_identificacion_laboral tests/test_argentina_codigo_unico_de_identificacion_laboral.cpp tests/second_unit.cpp)
    target_link_libraries(test_argentina_codigo_unico_de_identificacion_laboral PRIVATE publicprojects::argentina_codigo_unico_de_identificacion_laboral)
    set_target_properties(test_argentina_codigo_unico_de_identificacion_laboral PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_argentina_codigo_unico_de_identificacion_laboral PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_argentina_codigo_unico_de_identificacion_laboral PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_argentina_codigo_unico_de_identificacion_laboral COMMAND test_argentina_codigo_unico_de_identificacion_laboral)
  endif()
endif()
