cmake_minimum_required(VERSION 3.16)

project(belgique_numero_de_registre_national
  VERSION 0.1.0
  DESCRIPTION "Validate the National Register Number (NRN) of Belgium"
  HOMEPAGE_URL "https://github.com/publicprojects-io/belgique-numero-de-registre-national/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::belgique_numero_de_registre_national to get the include path and C++17.
add_library(belgique_numero_de_registre_national INTERFACE)
add_library(publicprojects::belgique_numero_de_registre_national ALIAS belgique_numero_de_registre_national)
target_include_directories(belgique_numero_de_registre_national INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(belgique_numero_de_registre_national INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(belgique_numero_de_registre_national CONFIG REQUIRED) provides publicprojects::belgique_numero_de_registre_national.
install(TARGETS belgique_numero_de_registre_national EXPORT belgique_numero_de_registre_national-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT belgique_numero_de_registre_national-targets
  FILE belgique_numero_de_registre_nationalConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/belgique_numero_de_registre_national)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_belgique_numero_de_registre_national tests/test_belgique_numero_de_registre_national.cpp tests/second_unit.cpp)
    target_link_libraries(test_belgique_numero_de_registre_national PRIVATE publicprojects::belgique_numero_de_registre_national)
    set_target_properties(test_belgique_numero_de_registre_national PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_belgique_numero_de_registre_national PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_belgique_numero_de_registre_national PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_belgique_numero_de_registre_national COMMAND test_belgique_numero_de_registre_national)
  endif()
endif()
