cmake_minimum_required(VERSION 3.16)

project(yisrael_teudat_zehut
  VERSION 0.1.1
  DESCRIPTION "Validate the Israeli Identity Number of Israel"
  HOMEPAGE_URL "https://github.com/publicprojects-io/yisrael-teudat-zehut/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::yisrael_teudat_zehut to get the include path and C++17.
add_library(yisrael_teudat_zehut INTERFACE)
add_library(publicprojects::yisrael_teudat_zehut ALIAS yisrael_teudat_zehut)
target_include_directories(yisrael_teudat_zehut INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(yisrael_teudat_zehut INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(yisrael_teudat_zehut CONFIG REQUIRED) provides publicprojects::yisrael_teudat_zehut.
install(TARGETS yisrael_teudat_zehut EXPORT yisrael_teudat_zehut-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT yisrael_teudat_zehut-targets
  FILE yisrael_teudat_zehutConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/yisrael_teudat_zehut)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_yisrael_teudat_zehut tests/test_yisrael_teudat_zehut.cpp tests/second_unit.cpp)
    target_link_libraries(test_yisrael_teudat_zehut PRIVATE publicprojects::yisrael_teudat_zehut)
    set_target_properties(test_yisrael_teudat_zehut PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_yisrael_teudat_zehut PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_yisrael_teudat_zehut PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_yisrael_teudat_zehut COMMAND test_yisrael_teudat_zehut)
  endif()
endif()
