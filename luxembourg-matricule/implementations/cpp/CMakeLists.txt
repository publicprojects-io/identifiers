cmake_minimum_required(VERSION 3.16)

project(luxembourg_matricule
  VERSION 0.1.1
  DESCRIPTION "Validate the National Identification Number (Matricule) of Luxembourg"
  HOMEPAGE_URL "https://github.com/publicprojects-io/luxembourg-matricule/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::luxembourg_matricule to get the include path and C++17.
add_library(luxembourg_matricule INTERFACE)
add_library(publicprojects::luxembourg_matricule ALIAS luxembourg_matricule)
target_include_directories(luxembourg_matricule INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(luxembourg_matricule INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(luxembourg_matricule CONFIG REQUIRED) provides publicprojects::luxembourg_matricule.
install(TARGETS luxembourg_matricule EXPORT luxembourg_matricule-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT luxembourg_matricule-targets
  FILE luxembourg_matriculeConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/luxembourg_matricule)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_luxembourg_matricule tests/test_luxembourg_matricule.cpp tests/second_unit.cpp)
    target_link_libraries(test_luxembourg_matricule PRIVATE publicprojects::luxembourg_matricule)
    set_target_properties(test_luxembourg_matricule PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_luxembourg_matricule PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_luxembourg_matricule PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_luxembourg_matricule COMMAND test_luxembourg_matricule)
  endif()
endif()
