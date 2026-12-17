cmake_minimum_required(VERSION 3.16)

project(ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami
  VERSION 0.1.0
  DESCRIPTION "Validate the Personal Identification Number of an Individual (PINFL) of Uzbekistan"
  HOMEPAGE_URL "https://github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami to get the include path and C++17.
add_library(ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami INTERFACE)
add_library(publicprojects::ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami ALIAS ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami)
target_include_directories(ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami CONFIG REQUIRED) provides publicprojects::ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.
install(TARGETS ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami EXPORT ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami-targets
  FILE ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqamiConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami tests/test_ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.cpp tests/second_unit.cpp)
    target_link_libraries(test_ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami PRIVATE publicprojects::ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami)
    set_target_properties(test_ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami COMMAND test_ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami)
  endif()
endif()
