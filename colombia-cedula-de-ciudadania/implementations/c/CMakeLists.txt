# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(colombia_cedula_de_ciudadania LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(colombia_cedula_de_ciudadania STATIC src/colombia_cedula_de_ciudadania.c)
target_include_directories(colombia_cedula_de_ciudadania PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(colombia_cedula_de_ciudadania PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_colombia_cedula_de_ciudadania tests/test_colombia_cedula_de_ciudadania.c)
  target_link_libraries(test_colombia_cedula_de_ciudadania PRIVATE colombia_cedula_de_ciudadania)
  if(NOT MSVC)
    target_compile_options(test_colombia_cedula_de_ciudadania PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_colombia_cedula_de_ciudadania COMMAND test_colombia_cedula_de_ciudadania)
endif()
