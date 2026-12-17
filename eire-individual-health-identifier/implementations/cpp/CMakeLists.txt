cmake_minimum_required(VERSION 3.16)

project(eire_individual_health_identifier
  VERSION 0.1.1
  DESCRIPTION "Validate the Individual Health Identifier (IHI) of Eire"
  HOMEPAGE_URL "https://github.com/publicprojects-io/eire-individual-health-identifier/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::eire_individual_health_identifier to get the include path and C++17.
add_library(eire_individual_health_identifier INTERFACE)
add_library(publicprojects::eire_individual_health_identifier ALIAS eire_individual_health_identifier)
target_include_directories(eire_individual_health_identifier INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(eire_individual_health_identifier INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(eire_individual_health_identifier CONFIG REQUIRED) provides publicprojects::eire_individual_health_identifier.
install(TARGETS eire_individual_health_identifier EXPORT eire_individual_health_identifier-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT eire_individual_health_identifier-targets
  FILE eire_individual_health_identifierConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/eire_individual_health_identifier)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_eire_individual_health_identifier tests/test_eire_individual_health_identifier.cpp tests/second_unit.cpp)
    target_link_libraries(test_eire_individual_health_identifier PRIVATE publicprojects::eire_individual_health_identifier)
    set_target_properties(test_eire_individual_health_identifier PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_eire_individual_health_identifier PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_eire_individual_health_identifier PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_eire_individual_health_identifier COMMAND test_eire_individual_health_identifier)
  endif()
endif()
