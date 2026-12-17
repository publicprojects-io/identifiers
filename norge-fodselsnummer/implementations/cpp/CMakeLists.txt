cmake_minimum_required(VERSION 3.16)

project(norge_fodselsnummer
  VERSION 0.1.1
  DESCRIPTION "Validate the Birth Number / 11-digit Personal ID of Norway"
  HOMEPAGE_URL "https://github.com/publicprojects-io/norge-fodselsnummer/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::norge_fodselsnummer to get the include path and C++17.
add_library(norge_fodselsnummer INTERFACE)
add_library(publicprojects::norge_fodselsnummer ALIAS norge_fodselsnummer)
target_include_directories(norge_fodselsnummer INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(norge_fodselsnummer INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(norge_fodselsnummer CONFIG REQUIRED) provides publicprojects::norge_fodselsnummer.
install(TARGETS norge_fodselsnummer EXPORT norge_fodselsnummer-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT norge_fodselsnummer-targets
  FILE norge_fodselsnummerConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/norge_fodselsnummer)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_norge_fodselsnummer tests/test_norge_fodselsnummer.cpp tests/second_unit.cpp)
    target_link_libraries(test_norge_fodselsnummer PRIVATE publicprojects::norge_fodselsnummer)
    set_target_properties(test_norge_fodselsnummer PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_norge_fodselsnummer PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_norge_fodselsnummer PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_norge_fodselsnummer COMMAND test_norge_fodselsnummer)
  endif()
endif()
