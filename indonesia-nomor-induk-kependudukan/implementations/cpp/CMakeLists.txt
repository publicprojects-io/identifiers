cmake_minimum_required(VERSION 3.16)

project(indonesia_nomor_induk_kependudukan
  VERSION 0.1.1
  DESCRIPTION "Validate the Population Identification Number (NIK) of Indonesia"
  HOMEPAGE_URL "https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::indonesia_nomor_induk_kependudukan to get the include path and C++17.
add_library(indonesia_nomor_induk_kependudukan INTERFACE)
add_library(publicprojects::indonesia_nomor_induk_kependudukan ALIAS indonesia_nomor_induk_kependudukan)
target_include_directories(indonesia_nomor_induk_kependudukan INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(indonesia_nomor_induk_kependudukan INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(indonesia_nomor_induk_kependudukan CONFIG REQUIRED) provides publicprojects::indonesia_nomor_induk_kependudukan.
install(TARGETS indonesia_nomor_induk_kependudukan EXPORT indonesia_nomor_induk_kependudukan-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT indonesia_nomor_induk_kependudukan-targets
  FILE indonesia_nomor_induk_kependudukanConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/indonesia_nomor_induk_kependudukan)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_indonesia_nomor_induk_kependudukan tests/test_indonesia_nomor_induk_kependudukan.cpp tests/second_unit.cpp)
    target_link_libraries(test_indonesia_nomor_induk_kependudukan PRIVATE publicprojects::indonesia_nomor_induk_kependudukan)
    set_target_properties(test_indonesia_nomor_induk_kependudukan PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_indonesia_nomor_induk_kependudukan PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_indonesia_nomor_induk_kependudukan PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_indonesia_nomor_induk_kependudukan COMMAND test_indonesia_nomor_induk_kependudukan)
  endif()
endif()
