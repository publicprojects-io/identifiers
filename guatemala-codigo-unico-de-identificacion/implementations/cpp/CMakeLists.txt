cmake_minimum_required(VERSION 3.16)

project(guatemala_codigo_unico_de_identificacion
  VERSION 0.1.0
  DESCRIPTION "Validate the Unique Identification Code (CUI) of Guatemala"
  HOMEPAGE_URL "https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::guatemala_codigo_unico_de_identificacion to get the include path and C++17.
add_library(guatemala_codigo_unico_de_identificacion INTERFACE)
add_library(publicprojects::guatemala_codigo_unico_de_identificacion ALIAS guatemala_codigo_unico_de_identificacion)
target_include_directories(guatemala_codigo_unico_de_identificacion INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(guatemala_codigo_unico_de_identificacion INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(guatemala_codigo_unico_de_identificacion CONFIG REQUIRED) provides publicprojects::guatemala_codigo_unico_de_identificacion.
install(TARGETS guatemala_codigo_unico_de_identificacion EXPORT guatemala_codigo_unico_de_identificacion-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT guatemala_codigo_unico_de_identificacion-targets
  FILE guatemala_codigo_unico_de_identificacionConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/guatemala_codigo_unico_de_identificacion)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_guatemala_codigo_unico_de_identificacion tests/test_guatemala_codigo_unico_de_identificacion.cpp tests/second_unit.cpp)
    target_link_libraries(test_guatemala_codigo_unico_de_identificacion PRIVATE publicprojects::guatemala_codigo_unico_de_identificacion)
    set_target_properties(test_guatemala_codigo_unico_de_identificacion PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_guatemala_codigo_unico_de_identificacion PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_guatemala_codigo_unico_de_identificacion PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_guatemala_codigo_unico_de_identificacion COMMAND test_guatemala_codigo_unico_de_identificacion)
  endif()
endif()
