cmake_minimum_required(VERSION 3.16)

project(espana_tarjeta_sanitaria_individual
  VERSION 0.1.1
  DESCRIPTION "Validate the Individual Health Card (TSI) of Spain"
  HOMEPAGE_URL "https://github.com/publicprojects-io/espana-tarjeta-sanitaria-individual/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::espana_tarjeta_sanitaria_individual to get the include path and C++17.
add_library(espana_tarjeta_sanitaria_individual INTERFACE)
add_library(publicprojects::espana_tarjeta_sanitaria_individual ALIAS espana_tarjeta_sanitaria_individual)
target_include_directories(espana_tarjeta_sanitaria_individual INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(espana_tarjeta_sanitaria_individual INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(espana_tarjeta_sanitaria_individual CONFIG REQUIRED) provides publicprojects::espana_tarjeta_sanitaria_individual.
install(TARGETS espana_tarjeta_sanitaria_individual EXPORT espana_tarjeta_sanitaria_individual-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT espana_tarjeta_sanitaria_individual-targets
  FILE espana_tarjeta_sanitaria_individualConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/espana_tarjeta_sanitaria_individual)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_espana_tarjeta_sanitaria_individual tests/test_espana_tarjeta_sanitaria_individual.cpp tests/second_unit.cpp)
    target_link_libraries(test_espana_tarjeta_sanitaria_individual PRIVATE publicprojects::espana_tarjeta_sanitaria_individual)
    set_target_properties(test_espana_tarjeta_sanitaria_individual PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_espana_tarjeta_sanitaria_individual PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_espana_tarjeta_sanitaria_individual PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_espana_tarjeta_sanitaria_individual COMMAND test_espana_tarjeta_sanitaria_individual)
  endif()
endif()
