cmake_minimum_required(VERSION 3.16)

project(tuaisceart_eireann_health_and_care_number
  VERSION 0.1.0
  DESCRIPTION "Validate the Health and Care (H&C) Number of Tuaisceart Eireann"
  HOMEPAGE_URL "https://github.com/publicprojects-io/tuaisceart-eireann-health-and-care-number/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::tuaisceart_eireann_health_and_care_number to get the include path and C++17.
add_library(tuaisceart_eireann_health_and_care_number INTERFACE)
add_library(publicprojects::tuaisceart_eireann_health_and_care_number ALIAS tuaisceart_eireann_health_and_care_number)
target_include_directories(tuaisceart_eireann_health_and_care_number INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(tuaisceart_eireann_health_and_care_number INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(tuaisceart_eireann_health_and_care_number CONFIG REQUIRED) provides publicprojects::tuaisceart_eireann_health_and_care_number.
install(TARGETS tuaisceart_eireann_health_and_care_number EXPORT tuaisceart_eireann_health_and_care_number-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT tuaisceart_eireann_health_and_care_number-targets
  FILE tuaisceart_eireann_health_and_care_numberConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/tuaisceart_eireann_health_and_care_number)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_tuaisceart_eireann_health_and_care_number tests/test_tuaisceart_eireann_health_and_care_number.cpp tests/second_unit.cpp)
    target_link_libraries(test_tuaisceart_eireann_health_and_care_number PRIVATE publicprojects::tuaisceart_eireann_health_and_care_number)
    set_target_properties(test_tuaisceart_eireann_health_and_care_number PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_tuaisceart_eireann_health_and_care_number PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_tuaisceart_eireann_health_and_care_number PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_tuaisceart_eireann_health_and_care_number COMMAND test_tuaisceart_eireann_health_and_care_number)
  endif()
endif()
