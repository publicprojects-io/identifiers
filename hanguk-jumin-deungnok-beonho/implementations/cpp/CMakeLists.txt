cmake_minimum_required(VERSION 3.16)

project(hanguk_jumin_deungnok_beonho
  VERSION 0.1.1
  DESCRIPTION "Validate the Resident Registration Number (RRN) of South Korea"
  HOMEPAGE_URL "https://github.com/publicprojects-io/hanguk-jumin-deungnok-beonho/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::hanguk_jumin_deungnok_beonho to get the include path and C++17.
add_library(hanguk_jumin_deungnok_beonho INTERFACE)
add_library(publicprojects::hanguk_jumin_deungnok_beonho ALIAS hanguk_jumin_deungnok_beonho)
target_include_directories(hanguk_jumin_deungnok_beonho INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(hanguk_jumin_deungnok_beonho INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(hanguk_jumin_deungnok_beonho CONFIG REQUIRED) provides publicprojects::hanguk_jumin_deungnok_beonho.
install(TARGETS hanguk_jumin_deungnok_beonho EXPORT hanguk_jumin_deungnok_beonho-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT hanguk_jumin_deungnok_beonho-targets
  FILE hanguk_jumin_deungnok_beonhoConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/hanguk_jumin_deungnok_beonho)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_hanguk_jumin_deungnok_beonho tests/test_hanguk_jumin_deungnok_beonho.cpp tests/second_unit.cpp)
    target_link_libraries(test_hanguk_jumin_deungnok_beonho PRIVATE publicprojects::hanguk_jumin_deungnok_beonho)
    set_target_properties(test_hanguk_jumin_deungnok_beonho PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_hanguk_jumin_deungnok_beonho PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_hanguk_jumin_deungnok_beonho PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_hanguk_jumin_deungnok_beonho COMMAND test_hanguk_jumin_deungnok_beonho)
  endif()
endif()
