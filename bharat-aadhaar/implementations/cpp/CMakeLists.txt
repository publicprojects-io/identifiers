cmake_minimum_required(VERSION 3.16)

project(bharat_aadhaar
  VERSION 0.1.0
  DESCRIPTION "Validate the Aadhaar of India"
  HOMEPAGE_URL "https://github.com/publicprojects-io/bharat-aadhaar/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::bharat_aadhaar to get the include path and C++17.
add_library(bharat_aadhaar INTERFACE)
add_library(publicprojects::bharat_aadhaar ALIAS bharat_aadhaar)
target_include_directories(bharat_aadhaar INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(bharat_aadhaar INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(bharat_aadhaar CONFIG REQUIRED) provides publicprojects::bharat_aadhaar.
install(TARGETS bharat_aadhaar EXPORT bharat_aadhaar-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT bharat_aadhaar-targets
  FILE bharat_aadhaarConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/bharat_aadhaar)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_bharat_aadhaar tests/test_bharat_aadhaar.cpp tests/second_unit.cpp)
    target_link_libraries(test_bharat_aadhaar PRIVATE publicprojects::bharat_aadhaar)
    set_target_properties(test_bharat_aadhaar PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_bharat_aadhaar PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_bharat_aadhaar PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_bharat_aadhaar COMMAND test_bharat_aadhaar)
  endif()
endif()
