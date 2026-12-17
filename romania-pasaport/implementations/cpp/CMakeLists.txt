cmake_minimum_required(VERSION 3.16)

project(romania_pasaport
  VERSION 0.1.1
  DESCRIPTION "Validate the National Passport Number of Romania"
  HOMEPAGE_URL "https://github.com/publicprojects-io/romania-pasaport/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::romania_pasaport to get the include path and C++17.
add_library(romania_pasaport INTERFACE)
add_library(publicprojects::romania_pasaport ALIAS romania_pasaport)
target_include_directories(romania_pasaport INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(romania_pasaport INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(romania_pasaport CONFIG REQUIRED) provides publicprojects::romania_pasaport.
install(TARGETS romania_pasaport EXPORT romania_pasaport-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT romania_pasaport-targets
  FILE romania_pasaportConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/romania_pasaport)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_romania_pasaport tests/test_romania_pasaport.cpp tests/second_unit.cpp)
    target_link_libraries(test_romania_pasaport PRIVATE publicprojects::romania_pasaport)
    set_target_properties(test_romania_pasaport PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_romania_pasaport PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_romania_pasaport PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_romania_pasaport COMMAND test_romania_pasaport)
  endif()
endif()
