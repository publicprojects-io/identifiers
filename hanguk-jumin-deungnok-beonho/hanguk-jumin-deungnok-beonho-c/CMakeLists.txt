# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(hanguk_jumin_deungnok_beonho LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(hanguk_jumin_deungnok_beonho STATIC src/hanguk_jumin_deungnok_beonho.c)
target_include_directories(hanguk_jumin_deungnok_beonho PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(hanguk_jumin_deungnok_beonho PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_hanguk_jumin_deungnok_beonho tests/test_hanguk_jumin_deungnok_beonho.c)
  target_link_libraries(test_hanguk_jumin_deungnok_beonho PRIVATE hanguk_jumin_deungnok_beonho)
  if(NOT MSVC)
    target_compile_options(test_hanguk_jumin_deungnok_beonho PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_hanguk_jumin_deungnok_beonho COMMAND test_hanguk_jumin_deungnok_beonho)
endif()
