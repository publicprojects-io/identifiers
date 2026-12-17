cmake_minimum_required(VERSION 3.16)

project(turkiye_tc_kimlik_numarasi
  VERSION 0.1.0
  DESCRIPTION "Validate the Turkish Republic Identity Number of Turkey"
  HOMEPAGE_URL "https://github.com/publicprojects-io/turkiye-tc-kimlik-numarasi/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::turkiye_tc_kimlik_numarasi to get the include path and C++17.
add_library(turkiye_tc_kimlik_numarasi INTERFACE)
add_library(publicprojects::turkiye_tc_kimlik_numarasi ALIAS turkiye_tc_kimlik_numarasi)
target_include_directories(turkiye_tc_kimlik_numarasi INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(turkiye_tc_kimlik_numarasi INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(turkiye_tc_kimlik_numarasi CONFIG REQUIRED) provides publicprojects::turkiye_tc_kimlik_numarasi.
install(TARGETS turkiye_tc_kimlik_numarasi EXPORT turkiye_tc_kimlik_numarasi-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT turkiye_tc_kimlik_numarasi-targets
  FILE turkiye_tc_kimlik_numarasiConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/turkiye_tc_kimlik_numarasi)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_turkiye_tc_kimlik_numarasi tests/test_turkiye_tc_kimlik_numarasi.cpp tests/second_unit.cpp)
    target_link_libraries(test_turkiye_tc_kimlik_numarasi PRIVATE publicprojects::turkiye_tc_kimlik_numarasi)
    set_target_properties(test_turkiye_tc_kimlik_numarasi PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_turkiye_tc_kimlik_numarasi PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_turkiye_tc_kimlik_numarasi PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_turkiye_tc_kimlik_numarasi COMMAND test_turkiye_tc_kimlik_numarasi)
  endif()
endif()
