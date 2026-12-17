# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(sakartvelo_piradi_nomeri LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(sakartvelo_piradi_nomeri STATIC src/sakartvelo_piradi_nomeri.c)
target_include_directories(sakartvelo_piradi_nomeri PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(sakartvelo_piradi_nomeri PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_sakartvelo_piradi_nomeri tests/test_sakartvelo_piradi_nomeri.c)
  target_link_libraries(test_sakartvelo_piradi_nomeri PRIVATE sakartvelo_piradi_nomeri)
  if(NOT MSVC)
    target_compile_options(test_sakartvelo_piradi_nomeri PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_sakartvelo_piradi_nomeri COMMAND test_sakartvelo_piradi_nomeri)
endif()
