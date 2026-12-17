cmake_minimum_required(VERSION 3.16)

project(united_states_social_security_number
  VERSION 0.1.1
  DESCRIPTION "Validate the Social Security Number (SSN) of United States"
  HOMEPAGE_URL "https://github.com/publicprojects-io/united-states-social-security-number/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::united_states_social_security_number to get the include path and C++17.
add_library(united_states_social_security_number INTERFACE)
add_library(publicprojects::united_states_social_security_number ALIAS united_states_social_security_number)
target_include_directories(united_states_social_security_number INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(united_states_social_security_number INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(united_states_social_security_number CONFIG REQUIRED) provides publicprojects::united_states_social_security_number.
install(TARGETS united_states_social_security_number EXPORT united_states_social_security_number-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT united_states_social_security_number-targets
  FILE united_states_social_security_numberConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/united_states_social_security_number)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_united_states_social_security_number tests/test_united_states_social_security_number.cpp tests/second_unit.cpp)
    target_link_libraries(test_united_states_social_security_number PRIVATE publicprojects::united_states_social_security_number)
    set_target_properties(test_united_states_social_security_number PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_united_states_social_security_number PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_united_states_social_security_number PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_united_states_social_security_number COMMAND test_united_states_social_security_number)
  endif()
endif()
