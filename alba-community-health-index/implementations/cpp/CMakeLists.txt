cmake_minimum_required(VERSION 3.16)

project(alba_community_health_index
  VERSION 0.1.0
  DESCRIPTION "Validate the Community Health Index (CHI) Number of Scotland"
  HOMEPAGE_URL "https://github.com/publicprojects-io/alba-community-health-index/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::alba_community_health_index to get the include path and C++17.
add_library(alba_community_health_index INTERFACE)
add_library(publicprojects::alba_community_health_index ALIAS alba_community_health_index)
target_include_directories(alba_community_health_index INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(alba_community_health_index INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(alba_community_health_index CONFIG REQUIRED) provides publicprojects::alba_community_health_index.
install(TARGETS alba_community_health_index EXPORT alba_community_health_index-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT alba_community_health_index-targets
  FILE alba_community_health_indexConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/alba_community_health_index)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_alba_community_health_index tests/test_alba_community_health_index.cpp tests/second_unit.cpp)
    target_link_libraries(test_alba_community_health_index PRIVATE publicprojects::alba_community_health_index)
    set_target_properties(test_alba_community_health_index PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_alba_community_health_index PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_alba_community_health_index PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_alba_community_health_index COMMAND test_alba_community_health_index)
  endif()
endif()
