cmake_minimum_required(VERSION 3.16)

project(iran_kod_e_melli
  VERSION 0.1.0
  DESCRIPTION "Validate the National Code of Iran"
  HOMEPAGE_URL "https://github.com/publicprojects-io/iran-kod-e-melli/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::iran_kod_e_melli to get the include path and C++17.
add_library(iran_kod_e_melli INTERFACE)
add_library(publicprojects::iran_kod_e_melli ALIAS iran_kod_e_melli)
target_include_directories(iran_kod_e_melli INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(iran_kod_e_melli INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(iran_kod_e_melli CONFIG REQUIRED) provides publicprojects::iran_kod_e_melli.
install(TARGETS iran_kod_e_melli EXPORT iran_kod_e_melli-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT iran_kod_e_melli-targets
  FILE iran_kod_e_melliConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/iran_kod_e_melli)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_iran_kod_e_melli tests/test_iran_kod_e_melli.cpp tests/second_unit.cpp)
    target_link_libraries(test_iran_kod_e_melli PRIVATE publicprojects::iran_kod_e_melli)
    set_target_properties(test_iran_kod_e_melli PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_iran_kod_e_melli PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_iran_kod_e_melli PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_iran_kod_e_melli COMMAND test_iran_kod_e_melli)
  endif()
endif()
