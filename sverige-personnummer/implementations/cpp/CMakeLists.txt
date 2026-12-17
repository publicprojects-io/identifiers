cmake_minimum_required(VERSION 3.16)

project(sverige_personnummer
  VERSION 0.1.0
  DESCRIPTION "Validate the Personal Identity Number of Sweden"
  HOMEPAGE_URL "https://github.com/publicprojects-io/sverige-personnummer/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::sverige_personnummer to get the include path and C++17.
add_library(sverige_personnummer INTERFACE)
add_library(publicprojects::sverige_personnummer ALIAS sverige_personnummer)
target_include_directories(sverige_personnummer INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(sverige_personnummer INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(sverige_personnummer CONFIG REQUIRED) provides publicprojects::sverige_personnummer.
install(TARGETS sverige_personnummer EXPORT sverige_personnummer-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT sverige_personnummer-targets
  FILE sverige_personnummerConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/sverige_personnummer)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_sverige_personnummer tests/test_sverige_personnummer.cpp tests/second_unit.cpp)
    target_link_libraries(test_sverige_personnummer PRIVATE publicprojects::sverige_personnummer)
    set_target_properties(test_sverige_personnummer PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_sverige_personnummer PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_sverige_personnummer PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_sverige_personnummer COMMAND test_sverige_personnummer)
  endif()
endif()
