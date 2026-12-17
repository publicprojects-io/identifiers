cmake_minimum_required(VERSION 3.16)

project(slovensko_rodne_cislo
  VERSION 0.1.1
  DESCRIPTION "Validate the Birth Number / Personal Number of Slovakia"
  HOMEPAGE_URL "https://github.com/publicprojects-io/slovensko-rodne-cislo/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::slovensko_rodne_cislo to get the include path and C++17.
add_library(slovensko_rodne_cislo INTERFACE)
add_library(publicprojects::slovensko_rodne_cislo ALIAS slovensko_rodne_cislo)
target_include_directories(slovensko_rodne_cislo INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(slovensko_rodne_cislo INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(slovensko_rodne_cislo CONFIG REQUIRED) provides publicprojects::slovensko_rodne_cislo.
install(TARGETS slovensko_rodne_cislo EXPORT slovensko_rodne_cislo-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT slovensko_rodne_cislo-targets
  FILE slovensko_rodne_cisloConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/slovensko_rodne_cislo)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_slovensko_rodne_cislo tests/test_slovensko_rodne_cislo.cpp tests/second_unit.cpp)
    target_link_libraries(test_slovensko_rodne_cislo PRIVATE publicprojects::slovensko_rodne_cislo)
    set_target_properties(test_slovensko_rodne_cislo PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_slovensko_rodne_cislo PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_slovensko_rodne_cislo PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_slovensko_rodne_cislo COMMAND test_slovensko_rodne_cislo)
  endif()
endif()
