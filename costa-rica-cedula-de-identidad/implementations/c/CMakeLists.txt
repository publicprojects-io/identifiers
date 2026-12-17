# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(costa_rica_cedula_de_identidad LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(costa_rica_cedula_de_identidad STATIC src/costa_rica_cedula_de_identidad.c)
target_include_directories(costa_rica_cedula_de_identidad PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(costa_rica_cedula_de_identidad PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_costa_rica_cedula_de_identidad tests/test_costa_rica_cedula_de_identidad.c)
  target_link_libraries(test_costa_rica_cedula_de_identidad PRIVATE costa_rica_cedula_de_identidad)
  if(NOT MSVC)
    target_compile_options(test_costa_rica_cedula_de_identidad PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_costa_rica_cedula_de_identidad COMMAND test_costa_rica_cedula_de_identidad)
endif()
