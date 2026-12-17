cmake_minimum_required(VERSION 3.16)

project(nederland_paspoort_nummer
  VERSION 0.1.1
  DESCRIPTION "Validate the National Passport Number of Netherlands"
  HOMEPAGE_URL "https://github.com/publicprojects-io/nederland-paspoort-nummer/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::nederland_paspoort_nummer to get the include path and C++17.
add_library(nederland_paspoort_nummer INTERFACE)
add_library(publicprojects::nederland_paspoort_nummer ALIAS nederland_paspoort_nummer)
target_include_directories(nederland_paspoort_nummer INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(nederland_paspoort_nummer INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(nederland_paspoort_nummer CONFIG REQUIRED) provides publicprojects::nederland_paspoort_nummer.
install(TARGETS nederland_paspoort_nummer EXPORT nederland_paspoort_nummer-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT nederland_paspoort_nummer-targets
  FILE nederland_paspoort_nummerConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/nederland_paspoort_nummer)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_nederland_paspoort_nummer tests/test_nederland_paspoort_nummer.cpp tests/second_unit.cpp)
    target_link_libraries(test_nederland_paspoort_nummer PRIVATE publicprojects::nederland_paspoort_nummer)
    set_target_properties(test_nederland_paspoort_nummer PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_nederland_paspoort_nummer PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_nederland_paspoort_nummer PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_nederland_paspoort_nummer COMMAND test_nederland_paspoort_nummer)
  endif()
endif()
