cmake_minimum_required(VERSION 3.16)

project(sakartvelo_piradi_nomeri
  VERSION 0.1.0
  DESCRIPTION "Validate the Personal Number of Georgia"
  HOMEPAGE_URL "https://github.com/publicprojects-io/sakartvelo-piradi-nomeri/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::sakartvelo_piradi_nomeri to get the include path and C++17.
add_library(sakartvelo_piradi_nomeri INTERFACE)
add_library(publicprojects::sakartvelo_piradi_nomeri ALIAS sakartvelo_piradi_nomeri)
target_include_directories(sakartvelo_piradi_nomeri INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(sakartvelo_piradi_nomeri INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(sakartvelo_piradi_nomeri CONFIG REQUIRED) provides publicprojects::sakartvelo_piradi_nomeri.
install(TARGETS sakartvelo_piradi_nomeri EXPORT sakartvelo_piradi_nomeri-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT sakartvelo_piradi_nomeri-targets
  FILE sakartvelo_piradi_nomeriConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/sakartvelo_piradi_nomeri)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_sakartvelo_piradi_nomeri tests/test_sakartvelo_piradi_nomeri.cpp tests/second_unit.cpp)
    target_link_libraries(test_sakartvelo_piradi_nomeri PRIVATE publicprojects::sakartvelo_piradi_nomeri)
    set_target_properties(test_sakartvelo_piradi_nomeri PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_sakartvelo_piradi_nomeri PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_sakartvelo_piradi_nomeri PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_sakartvelo_piradi_nomeri COMMAND test_sakartvelo_piradi_nomeri)
  endif()
endif()
