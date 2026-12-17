cmake_minimum_required(VERSION 3.16)

project(qatar_al_raqm_al_shakhsi
  VERSION 0.1.0
  DESCRIPTION "Validate the Qatar ID Number (QID) of Qatar"
  HOMEPAGE_URL "https://github.com/publicprojects-io/qatar-al-raqm-al-shakhsi/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::qatar_al_raqm_al_shakhsi to get the include path and C++17.
add_library(qatar_al_raqm_al_shakhsi INTERFACE)
add_library(publicprojects::qatar_al_raqm_al_shakhsi ALIAS qatar_al_raqm_al_shakhsi)
target_include_directories(qatar_al_raqm_al_shakhsi INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(qatar_al_raqm_al_shakhsi INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(qatar_al_raqm_al_shakhsi CONFIG REQUIRED) provides publicprojects::qatar_al_raqm_al_shakhsi.
install(TARGETS qatar_al_raqm_al_shakhsi EXPORT qatar_al_raqm_al_shakhsi-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT qatar_al_raqm_al_shakhsi-targets
  FILE qatar_al_raqm_al_shakhsiConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/qatar_al_raqm_al_shakhsi)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_qatar_al_raqm_al_shakhsi tests/test_qatar_al_raqm_al_shakhsi.cpp tests/second_unit.cpp)
    target_link_libraries(test_qatar_al_raqm_al_shakhsi PRIVATE publicprojects::qatar_al_raqm_al_shakhsi)
    set_target_properties(test_qatar_al_raqm_al_shakhsi PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_qatar_al_raqm_al_shakhsi PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_qatar_al_raqm_al_shakhsi PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_qatar_al_raqm_al_shakhsi COMMAND test_qatar_al_raqm_al_shakhsi)
  endif()
endif()
