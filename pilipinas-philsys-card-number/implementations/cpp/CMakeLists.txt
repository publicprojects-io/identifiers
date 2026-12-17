cmake_minimum_required(VERSION 3.16)

project(pilipinas_philsys_card_number
  VERSION 0.1.1
  DESCRIPTION "Validate the PhilSys Card Number (PCN) of Philippines"
  HOMEPAGE_URL "https://github.com/publicprojects-io/pilipinas-philsys-card-number/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::pilipinas_philsys_card_number to get the include path and C++17.
add_library(pilipinas_philsys_card_number INTERFACE)
add_library(publicprojects::pilipinas_philsys_card_number ALIAS pilipinas_philsys_card_number)
target_include_directories(pilipinas_philsys_card_number INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(pilipinas_philsys_card_number INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(pilipinas_philsys_card_number CONFIG REQUIRED) provides publicprojects::pilipinas_philsys_card_number.
install(TARGETS pilipinas_philsys_card_number EXPORT pilipinas_philsys_card_number-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT pilipinas_philsys_card_number-targets
  FILE pilipinas_philsys_card_numberConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/pilipinas_philsys_card_number)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_pilipinas_philsys_card_number tests/test_pilipinas_philsys_card_number.cpp tests/second_unit.cpp)
    target_link_libraries(test_pilipinas_philsys_card_number PRIVATE publicprojects::pilipinas_philsys_card_number)
    set_target_properties(test_pilipinas_philsys_card_number PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_pilipinas_philsys_card_number PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_pilipinas_philsys_card_number PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_pilipinas_philsys_card_number COMMAND test_pilipinas_philsys_card_number)
  endif()
endif()
