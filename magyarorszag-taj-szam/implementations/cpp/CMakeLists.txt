cmake_minimum_required(VERSION 3.16)

project(magyarorszag_taj_szam
  VERSION 0.1.0
  DESCRIPTION "Validate the Social Security Identification Sign (TAJ) of Hungary"
  HOMEPAGE_URL "https://github.com/publicprojects-io/magyarorszag-taj-szam/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::magyarorszag_taj_szam to get the include path and C++17.
add_library(magyarorszag_taj_szam INTERFACE)
add_library(publicprojects::magyarorszag_taj_szam ALIAS magyarorszag_taj_szam)
target_include_directories(magyarorszag_taj_szam INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(magyarorszag_taj_szam INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(magyarorszag_taj_szam CONFIG REQUIRED) provides publicprojects::magyarorszag_taj_szam.
install(TARGETS magyarorszag_taj_szam EXPORT magyarorszag_taj_szam-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT magyarorszag_taj_szam-targets
  FILE magyarorszag_taj_szamConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/magyarorszag_taj_szam)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_magyarorszag_taj_szam tests/test_magyarorszag_taj_szam.cpp tests/second_unit.cpp)
    target_link_libraries(test_magyarorszag_taj_szam PRIVATE publicprojects::magyarorszag_taj_szam)
    set_target_properties(test_magyarorszag_taj_szam PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_magyarorszag_taj_szam PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_magyarorszag_taj_szam PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_magyarorszag_taj_szam COMMAND test_magyarorszag_taj_szam)
  endif()
endif()
