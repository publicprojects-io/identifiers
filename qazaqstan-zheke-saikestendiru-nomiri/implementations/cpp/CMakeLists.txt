cmake_minimum_required(VERSION 3.16)

project(qazaqstan_zheke_saikestendiru_nomiri
  VERSION 0.1.1
  DESCRIPTION "Validate the Individual Identification Number (IIN) of Kazakhstan"
  HOMEPAGE_URL "https://github.com/publicprojects-io/qazaqstan-zheke-saikestendiru-nomiri/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::qazaqstan_zheke_saikestendiru_nomiri to get the include path and C++17.
add_library(qazaqstan_zheke_saikestendiru_nomiri INTERFACE)
add_library(publicprojects::qazaqstan_zheke_saikestendiru_nomiri ALIAS qazaqstan_zheke_saikestendiru_nomiri)
target_include_directories(qazaqstan_zheke_saikestendiru_nomiri INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(qazaqstan_zheke_saikestendiru_nomiri INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(qazaqstan_zheke_saikestendiru_nomiri CONFIG REQUIRED) provides publicprojects::qazaqstan_zheke_saikestendiru_nomiri.
install(TARGETS qazaqstan_zheke_saikestendiru_nomiri EXPORT qazaqstan_zheke_saikestendiru_nomiri-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT qazaqstan_zheke_saikestendiru_nomiri-targets
  FILE qazaqstan_zheke_saikestendiru_nomiriConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/qazaqstan_zheke_saikestendiru_nomiri)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_qazaqstan_zheke_saikestendiru_nomiri tests/test_qazaqstan_zheke_saikestendiru_nomiri.cpp tests/second_unit.cpp)
    target_link_libraries(test_qazaqstan_zheke_saikestendiru_nomiri PRIVATE publicprojects::qazaqstan_zheke_saikestendiru_nomiri)
    set_target_properties(test_qazaqstan_zheke_saikestendiru_nomiri PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_qazaqstan_zheke_saikestendiru_nomiri PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_qazaqstan_zheke_saikestendiru_nomiri PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_qazaqstan_zheke_saikestendiru_nomiri COMMAND test_qazaqstan_zheke_saikestendiru_nomiri)
  endif()
endif()
