cmake_minimum_required(VERSION 3.16)

project(malaysia_kad_pengenalan
  VERSION 0.1.0
  DESCRIPTION "Validate the MyKad Number (NRIC) of Malaysia"
  HOMEPAGE_URL "https://github.com/publicprojects-io/malaysia-kad-pengenalan/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::malaysia_kad_pengenalan to get the include path and C++17.
add_library(malaysia_kad_pengenalan INTERFACE)
add_library(publicprojects::malaysia_kad_pengenalan ALIAS malaysia_kad_pengenalan)
target_include_directories(malaysia_kad_pengenalan INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(malaysia_kad_pengenalan INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(malaysia_kad_pengenalan CONFIG REQUIRED) provides publicprojects::malaysia_kad_pengenalan.
install(TARGETS malaysia_kad_pengenalan EXPORT malaysia_kad_pengenalan-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT malaysia_kad_pengenalan-targets
  FILE malaysia_kad_pengenalanConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/malaysia_kad_pengenalan)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_malaysia_kad_pengenalan tests/test_malaysia_kad_pengenalan.cpp tests/second_unit.cpp)
    target_link_libraries(test_malaysia_kad_pengenalan PRIVATE publicprojects::malaysia_kad_pengenalan)
    set_target_properties(test_malaysia_kad_pengenalan PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_malaysia_kad_pengenalan PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_malaysia_kad_pengenalan PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_malaysia_kad_pengenalan COMMAND test_malaysia_kad_pengenalan)
  endif()
endif()
