cmake_minimum_required(VERSION 3.16)

project(slovenija_emso
  VERSION 0.1.1
  DESCRIPTION "Validate the Unique Master Citizen Number (EMŠO) of Slovenia"
  HOMEPAGE_URL "https://github.com/publicprojects-io/slovenija-emso/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::slovenija_emso to get the include path and C++17.
add_library(slovenija_emso INTERFACE)
add_library(publicprojects::slovenija_emso ALIAS slovenija_emso)
target_include_directories(slovenija_emso INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(slovenija_emso INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(slovenija_emso CONFIG REQUIRED) provides publicprojects::slovenija_emso.
install(TARGETS slovenija_emso EXPORT slovenija_emso-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT slovenija_emso-targets
  FILE slovenija_emsoConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/slovenija_emso)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_slovenija_emso tests/test_slovenija_emso.cpp tests/second_unit.cpp)
    target_link_libraries(test_slovenija_emso PRIVATE publicprojects::slovenija_emso)
    set_target_properties(test_slovenija_emso PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_slovenija_emso PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_slovenija_emso PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_slovenija_emso COMMAND test_slovenija_emso)
  endif()
endif()
