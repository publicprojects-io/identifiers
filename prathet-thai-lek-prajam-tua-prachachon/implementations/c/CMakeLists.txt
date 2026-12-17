# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(prathet_thai_lek_prajam_tua_prachachon LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(prathet_thai_lek_prajam_tua_prachachon STATIC src/prathet_thai_lek_prajam_tua_prachachon.c)
target_include_directories(prathet_thai_lek_prajam_tua_prachachon PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(prathet_thai_lek_prajam_tua_prachachon PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_prathet_thai_lek_prajam_tua_prachachon tests/test_prathet_thai_lek_prajam_tua_prachachon.c)
  target_link_libraries(test_prathet_thai_lek_prajam_tua_prachachon PRIVATE prathet_thai_lek_prajam_tua_prachachon)
  if(NOT MSVC)
    target_compile_options(test_prathet_thai_lek_prajam_tua_prachachon PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_prathet_thai_lek_prajam_tua_prachachon COMMAND test_prathet_thai_lek_prajam_tua_prachachon)
endif()
