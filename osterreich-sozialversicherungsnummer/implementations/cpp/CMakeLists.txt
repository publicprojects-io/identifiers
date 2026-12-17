cmake_minimum_required(VERSION 3.16)

project(osterreich_sozialversicherungsnummer
  VERSION 0.1.1
  DESCRIPTION "Validate the Social Insurance Number (SVNR) of Austria"
  HOMEPAGE_URL "https://github.com/publicprojects-io/osterreich-sozialversicherungsnummer/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::osterreich_sozialversicherungsnummer to get the include path and C++17.
add_library(osterreich_sozialversicherungsnummer INTERFACE)
add_library(publicprojects::osterreich_sozialversicherungsnummer ALIAS osterreich_sozialversicherungsnummer)
target_include_directories(osterreich_sozialversicherungsnummer INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(osterreich_sozialversicherungsnummer INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(osterreich_sozialversicherungsnummer CONFIG REQUIRED) provides publicprojects::osterreich_sozialversicherungsnummer.
install(TARGETS osterreich_sozialversicherungsnummer EXPORT osterreich_sozialversicherungsnummer-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT osterreich_sozialversicherungsnummer-targets
  FILE osterreich_sozialversicherungsnummerConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/osterreich_sozialversicherungsnummer)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_osterreich_sozialversicherungsnummer tests/test_osterreich_sozialversicherungsnummer.cpp tests/second_unit.cpp)
    target_link_libraries(test_osterreich_sozialversicherungsnummer PRIVATE publicprojects::osterreich_sozialversicherungsnummer)
    set_target_properties(test_osterreich_sozialversicherungsnummer PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_osterreich_sozialversicherungsnummer PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_osterreich_sozialversicherungsnummer PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_osterreich_sozialversicherungsnummer COMMAND test_osterreich_sozialversicherungsnummer)
  endif()
endif()
