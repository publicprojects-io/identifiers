cmake_minimum_required(VERSION 3.16)

project(south_africa_identity_number
  VERSION 0.1.0
  DESCRIPTION "Validate the South African Identity Number of South Africa"
  HOMEPAGE_URL "https://github.com/publicprojects-io/south-africa-identity-number/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::south_africa_identity_number to get the include path and C++17.
add_library(south_africa_identity_number INTERFACE)
add_library(publicprojects::south_africa_identity_number ALIAS south_africa_identity_number)
target_include_directories(south_africa_identity_number INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(south_africa_identity_number INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(south_africa_identity_number CONFIG REQUIRED) provides publicprojects::south_africa_identity_number.
install(TARGETS south_africa_identity_number EXPORT south_africa_identity_number-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT south_africa_identity_number-targets
  FILE south_africa_identity_numberConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/south_africa_identity_number)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_south_africa_identity_number tests/test_south_africa_identity_number.cpp tests/second_unit.cpp)
    target_link_libraries(test_south_africa_identity_number PRIVATE publicprojects::south_africa_identity_number)
    set_target_properties(test_south_africa_identity_number PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_south_africa_identity_number PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_south_africa_identity_number PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_south_africa_identity_number COMMAND test_south_africa_identity_number)
  endif()
endif()
