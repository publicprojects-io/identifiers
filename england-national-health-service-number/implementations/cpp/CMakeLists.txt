cmake_minimum_required(VERSION 3.16)

project(england_national_health_service_number
  VERSION 0.1.0
  DESCRIPTION "Validate the National Health Service (NHS) Number of England"
  HOMEPAGE_URL "https://github.com/publicprojects-io/england-national-health-service-number/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::england_national_health_service_number to get the include path and C++17.
add_library(england_national_health_service_number INTERFACE)
add_library(publicprojects::england_national_health_service_number ALIAS england_national_health_service_number)
target_include_directories(england_national_health_service_number INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(england_national_health_service_number INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(england_national_health_service_number CONFIG REQUIRED) provides publicprojects::england_national_health_service_number.
install(TARGETS england_national_health_service_number EXPORT england_national_health_service_number-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT england_national_health_service_number-targets
  FILE england_national_health_service_numberConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/england_national_health_service_number)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_england_national_health_service_number tests/test_england_national_health_service_number.cpp tests/second_unit.cpp)
    target_link_libraries(test_england_national_health_service_number PRIVATE publicprojects::england_national_health_service_number)
    set_target_properties(test_england_national_health_service_number PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_england_national_health_service_number PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_england_national_health_service_number PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_england_national_health_service_number COMMAND test_england_national_health_service_number)
  endif()
endif()
