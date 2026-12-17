cmake_minimum_required(VERSION 3.16)

project(prathet_thai_lek_prajam_tua_prachachon
  VERSION 0.1.1
  DESCRIPTION "Validate the National Identification Number of Thailand"
  HOMEPAGE_URL "https://github.com/publicprojects-io/prathet-thai-lek-prajam-tua-prachachon/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::prathet_thai_lek_prajam_tua_prachachon to get the include path and C++17.
add_library(prathet_thai_lek_prajam_tua_prachachon INTERFACE)
add_library(publicprojects::prathet_thai_lek_prajam_tua_prachachon ALIAS prathet_thai_lek_prajam_tua_prachachon)
target_include_directories(prathet_thai_lek_prajam_tua_prachachon INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(prathet_thai_lek_prajam_tua_prachachon INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(prathet_thai_lek_prajam_tua_prachachon CONFIG REQUIRED) provides publicprojects::prathet_thai_lek_prajam_tua_prachachon.
install(TARGETS prathet_thai_lek_prajam_tua_prachachon EXPORT prathet_thai_lek_prajam_tua_prachachon-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT prathet_thai_lek_prajam_tua_prachachon-targets
  FILE prathet_thai_lek_prajam_tua_prachachonConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/prathet_thai_lek_prajam_tua_prachachon)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_prathet_thai_lek_prajam_tua_prachachon tests/test_prathet_thai_lek_prajam_tua_prachachon.cpp tests/second_unit.cpp)
    target_link_libraries(test_prathet_thai_lek_prajam_tua_prachachon PRIVATE publicprojects::prathet_thai_lek_prajam_tua_prachachon)
    set_target_properties(test_prathet_thai_lek_prajam_tua_prachachon PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_prathet_thai_lek_prajam_tua_prachachon PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_prathet_thai_lek_prajam_tua_prachachon PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_prathet_thai_lek_prajam_tua_prachachon COMMAND test_prathet_thai_lek_prajam_tua_prachachon)
  endif()
endif()
