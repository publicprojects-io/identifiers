cmake_minimum_required(VERSION 3.16)

project(lietuva_pasas
  VERSION 0.1.1
  DESCRIPTION "Validate the Lithuanian Passport Number of Lithuania"
  HOMEPAGE_URL "https://github.com/publicprojects-io/lietuva-pasas/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::lietuva_pasas to get the include path and C++17.
add_library(lietuva_pasas INTERFACE)
add_library(publicprojects::lietuva_pasas ALIAS lietuva_pasas)
target_include_directories(lietuva_pasas INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(lietuva_pasas INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(lietuva_pasas CONFIG REQUIRED) provides publicprojects::lietuva_pasas.
install(TARGETS lietuva_pasas EXPORT lietuva_pasas-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT lietuva_pasas-targets
  FILE lietuva_pasasConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/lietuva_pasas)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_lietuva_pasas tests/test_lietuva_pasas.cpp tests/second_unit.cpp)
    target_link_libraries(test_lietuva_pasas PRIVATE publicprojects::lietuva_pasas)
    set_target_properties(test_lietuva_pasas PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_lietuva_pasas PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_lietuva_pasas PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_lietuva_pasas COMMAND test_lietuva_pasas)
  endif()
endif()
