cmake_minimum_required(VERSION 3.16)

project(latvija_personas_kods
  VERSION 0.1.1
  DESCRIPTION "Validate the Personal Code of Latvia"
  HOMEPAGE_URL "https://github.com/publicprojects-io/latvija-personas-kods/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::latvija_personas_kods to get the include path and C++17.
add_library(latvija_personas_kods INTERFACE)
add_library(publicprojects::latvija_personas_kods ALIAS latvija_personas_kods)
target_include_directories(latvija_personas_kods INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(latvija_personas_kods INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(latvija_personas_kods CONFIG REQUIRED) provides publicprojects::latvija_personas_kods.
install(TARGETS latvija_personas_kods EXPORT latvija_personas_kods-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT latvija_personas_kods-targets
  FILE latvija_personas_kodsConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/latvija_personas_kods)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_latvija_personas_kods tests/test_latvija_personas_kods.cpp tests/second_unit.cpp)
    target_link_libraries(test_latvija_personas_kods PRIVATE publicprojects::latvija_personas_kods)
    set_target_properties(test_latvija_personas_kods PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_latvija_personas_kods PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_latvija_personas_kods PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_latvija_personas_kods COMMAND test_latvija_personas_kods)
  endif()
endif()
