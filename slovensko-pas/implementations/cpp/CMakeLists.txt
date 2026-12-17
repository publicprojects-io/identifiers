cmake_minimum_required(VERSION 3.16)

project(slovensko_pas
  VERSION 0.1.0
  DESCRIPTION "Validate the National Passport Number of Slovakia"
  HOMEPAGE_URL "https://github.com/publicprojects-io/slovensko-pas/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::slovensko_pas to get the include path and C++17.
add_library(slovensko_pas INTERFACE)
add_library(publicprojects::slovensko_pas ALIAS slovensko_pas)
target_include_directories(slovensko_pas INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(slovensko_pas INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(slovensko_pas CONFIG REQUIRED) provides publicprojects::slovensko_pas.
install(TARGETS slovensko_pas EXPORT slovensko_pas-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT slovensko_pas-targets
  FILE slovensko_pasConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/slovensko_pas)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_slovensko_pas tests/test_slovensko_pas.cpp tests/second_unit.cpp)
    target_link_libraries(test_slovensko_pas PRIVATE publicprojects::slovensko_pas)
    set_target_properties(test_slovensko_pas PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_slovensko_pas PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_slovensko_pas PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_slovensko_pas COMMAND test_slovensko_pas)
  endif()
endif()
