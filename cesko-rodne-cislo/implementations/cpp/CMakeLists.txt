cmake_minimum_required(VERSION 3.16)

project(cesko_rodne_cislo
  VERSION 0.1.0
  DESCRIPTION "Validate the Birth Number / National Identification Number of Czech Republic"
  HOMEPAGE_URL "https://github.com/publicprojects-io/cesko-rodne-cislo/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::cesko_rodne_cislo to get the include path and C++17.
add_library(cesko_rodne_cislo INTERFACE)
add_library(publicprojects::cesko_rodne_cislo ALIAS cesko_rodne_cislo)
target_include_directories(cesko_rodne_cislo INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(cesko_rodne_cislo INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(cesko_rodne_cislo CONFIG REQUIRED) provides publicprojects::cesko_rodne_cislo.
install(TARGETS cesko_rodne_cislo EXPORT cesko_rodne_cislo-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT cesko_rodne_cislo-targets
  FILE cesko_rodne_cisloConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/cesko_rodne_cislo)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_cesko_rodne_cislo tests/test_cesko_rodne_cislo.cpp tests/second_unit.cpp)
    target_link_libraries(test_cesko_rodne_cislo PRIVATE publicprojects::cesko_rodne_cislo)
    set_target_properties(test_cesko_rodne_cislo PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_cesko_rodne_cislo PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_cesko_rodne_cislo PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_cesko_rodne_cislo COMMAND test_cesko_rodne_cislo)
  endif()
endif()
