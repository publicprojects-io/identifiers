# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(indonesia_nomor_induk_kependudukan LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(indonesia_nomor_induk_kependudukan STATIC src/indonesia_nomor_induk_kependudukan.c)
target_include_directories(indonesia_nomor_induk_kependudukan PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(indonesia_nomor_induk_kependudukan PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_indonesia_nomor_induk_kependudukan tests/test_indonesia_nomor_induk_kependudukan.c)
  target_link_libraries(test_indonesia_nomor_induk_kependudukan PRIVATE indonesia_nomor_induk_kependudukan)
  if(NOT MSVC)
    target_compile_options(test_indonesia_nomor_induk_kependudukan PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_indonesia_nomor_induk_kependudukan COMMAND test_indonesia_nomor_induk_kependudukan)
endif()
