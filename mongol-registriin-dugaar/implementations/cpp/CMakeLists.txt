cmake_minimum_required(VERSION 3.16)

project(mongol_registriin_dugaar
  VERSION 0.1.1
  DESCRIPTION "Validate the Civil Registration Number of Mongolia"
  HOMEPAGE_URL "https://github.com/publicprojects-io/mongol-registriin-dugaar/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::mongol_registriin_dugaar to get the include path and C++17.
add_library(mongol_registriin_dugaar INTERFACE)
add_library(publicprojects::mongol_registriin_dugaar ALIAS mongol_registriin_dugaar)
target_include_directories(mongol_registriin_dugaar INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(mongol_registriin_dugaar INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(mongol_registriin_dugaar CONFIG REQUIRED) provides publicprojects::mongol_registriin_dugaar.
install(TARGETS mongol_registriin_dugaar EXPORT mongol_registriin_dugaar-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT mongol_registriin_dugaar-targets
  FILE mongol_registriin_dugaarConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/mongol_registriin_dugaar)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_mongol_registriin_dugaar tests/test_mongol_registriin_dugaar.cpp tests/second_unit.cpp)
    target_link_libraries(test_mongol_registriin_dugaar PRIVATE publicprojects::mongol_registriin_dugaar)
    set_target_properties(test_mongol_registriin_dugaar PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_mongol_registriin_dugaar PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_mongol_registriin_dugaar PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_mongol_registriin_dugaar COMMAND test_mongol_registriin_dugaar)
  endif()
endif()
