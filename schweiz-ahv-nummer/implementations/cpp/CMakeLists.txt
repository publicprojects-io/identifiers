cmake_minimum_required(VERSION 3.16)

project(schweiz_ahv_nummer
  VERSION 0.1.0
  DESCRIPTION "Validate the Swiss Social Security Number (AHV/AVS Number) of Switzerland"
  HOMEPAGE_URL "https://github.com/publicprojects-io/schweiz-ahv-nummer/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::schweiz_ahv_nummer to get the include path and C++17.
add_library(schweiz_ahv_nummer INTERFACE)
add_library(publicprojects::schweiz_ahv_nummer ALIAS schweiz_ahv_nummer)
target_include_directories(schweiz_ahv_nummer INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(schweiz_ahv_nummer INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(schweiz_ahv_nummer CONFIG REQUIRED) provides publicprojects::schweiz_ahv_nummer.
install(TARGETS schweiz_ahv_nummer EXPORT schweiz_ahv_nummer-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT schweiz_ahv_nummer-targets
  FILE schweiz_ahv_nummerConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/schweiz_ahv_nummer)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_schweiz_ahv_nummer tests/test_schweiz_ahv_nummer.cpp tests/second_unit.cpp)
    target_link_libraries(test_schweiz_ahv_nummer PRIVATE publicprojects::schweiz_ahv_nummer)
    set_target_properties(test_schweiz_ahv_nummer PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_schweiz_ahv_nummer PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_schweiz_ahv_nummer PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_schweiz_ahv_nummer COMMAND test_schweiz_ahv_nummer)
  endif()
endif()
