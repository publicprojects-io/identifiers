cmake_minimum_required(VERSION 3.16)

project(lietuva_asmens_kodas
  VERSION 0.1.1
  DESCRIPTION "Validate the Personal Code of Lithuania"
  HOMEPAGE_URL "https://github.com/publicprojects-io/lietuva-asmens-kodas/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::lietuva_asmens_kodas to get the include path and C++17.
add_library(lietuva_asmens_kodas INTERFACE)
add_library(publicprojects::lietuva_asmens_kodas ALIAS lietuva_asmens_kodas)
target_include_directories(lietuva_asmens_kodas INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(lietuva_asmens_kodas INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(lietuva_asmens_kodas CONFIG REQUIRED) provides publicprojects::lietuva_asmens_kodas.
install(TARGETS lietuva_asmens_kodas EXPORT lietuva_asmens_kodas-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT lietuva_asmens_kodas-targets
  FILE lietuva_asmens_kodasConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/lietuva_asmens_kodas)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_lietuva_asmens_kodas tests/test_lietuva_asmens_kodas.cpp tests/second_unit.cpp)
    target_link_libraries(test_lietuva_asmens_kodas PRIVATE publicprojects::lietuva_asmens_kodas)
    set_target_properties(test_lietuva_asmens_kodas PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_lietuva_asmens_kodas PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_lietuva_asmens_kodas PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_lietuva_asmens_kodas COMMAND test_lietuva_asmens_kodas)
  endif()
endif()
