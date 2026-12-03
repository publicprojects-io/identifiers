# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(romania_cod_numeric_personal LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(romania_cod_numeric_personal STATIC src/romania_cod_numeric_personal.c)
target_include_directories(romania_cod_numeric_personal PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(romania_cod_numeric_personal PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_romania_cod_numeric_personal tests/test_romania_cod_numeric_personal.c)
  target_link_libraries(test_romania_cod_numeric_personal PRIVATE romania_cod_numeric_personal)
  if(NOT MSVC)
    target_compile_options(test_romania_cod_numeric_personal PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_romania_cod_numeric_personal COMMAND test_romania_cod_numeric_personal)
endif()
