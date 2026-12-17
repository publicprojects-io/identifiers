cmake_minimum_required(VERSION 3.16)

project(bharat_ayushman_bharat_health_account_number
  VERSION 0.1.1
  DESCRIPTION "Validate the Ayushman Bharat Health Account (ABHA) Number of India"
  HOMEPAGE_URL "https://github.com/publicprojects-io/bharat-ayushman-bharat-health-account-number/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::bharat_ayushman_bharat_health_account_number to get the include path and C++17.
add_library(bharat_ayushman_bharat_health_account_number INTERFACE)
add_library(publicprojects::bharat_ayushman_bharat_health_account_number ALIAS bharat_ayushman_bharat_health_account_number)
target_include_directories(bharat_ayushman_bharat_health_account_number INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(bharat_ayushman_bharat_health_account_number INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(bharat_ayushman_bharat_health_account_number CONFIG REQUIRED) provides publicprojects::bharat_ayushman_bharat_health_account_number.
install(TARGETS bharat_ayushman_bharat_health_account_number EXPORT bharat_ayushman_bharat_health_account_number-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT bharat_ayushman_bharat_health_account_number-targets
  FILE bharat_ayushman_bharat_health_account_numberConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/bharat_ayushman_bharat_health_account_number)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_bharat_ayushman_bharat_health_account_number tests/test_bharat_ayushman_bharat_health_account_number.cpp tests/second_unit.cpp)
    target_link_libraries(test_bharat_ayushman_bharat_health_account_number PRIVATE publicprojects::bharat_ayushman_bharat_health_account_number)
    set_target_properties(test_bharat_ayushman_bharat_health_account_number PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_bharat_ayushman_bharat_health_account_number PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_bharat_ayushman_bharat_health_account_number PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_bharat_ayushman_bharat_health_account_number COMMAND test_bharat_ayushman_bharat_health_account_number)
  endif()
endif()
