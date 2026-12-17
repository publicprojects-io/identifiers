cmake_minimum_required(VERSION 3.16)

project(romania_cod_numeric_personal
  VERSION 0.1.1
  DESCRIPTION "Validate the Personal Numerical Code (CNP) of Romania"
  HOMEPAGE_URL "https://github.com/publicprojects-io/romania-cod-numeric-personal/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::romania_cod_numeric_personal to get the include path and C++17.
add_library(romania_cod_numeric_personal INTERFACE)
add_library(publicprojects::romania_cod_numeric_personal ALIAS romania_cod_numeric_personal)
target_include_directories(romania_cod_numeric_personal INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(romania_cod_numeric_personal INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(romania_cod_numeric_personal CONFIG REQUIRED) provides publicprojects::romania_cod_numeric_personal.
install(TARGETS romania_cod_numeric_personal EXPORT romania_cod_numeric_personal-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT romania_cod_numeric_personal-targets
  FILE romania_cod_numeric_personalConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/romania_cod_numeric_personal)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_romania_cod_numeric_personal tests/test_romania_cod_numeric_personal.cpp tests/second_unit.cpp)
    target_link_libraries(test_romania_cod_numeric_personal PRIVATE publicprojects::romania_cod_numeric_personal)
    set_target_properties(test_romania_cod_numeric_personal PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_romania_cod_numeric_personal PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_romania_cod_numeric_personal PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_romania_cod_numeric_personal COMMAND test_romania_cod_numeric_personal)
  endif()
endif()
