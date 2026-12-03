# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(mexico_clave_unica_de_registro_de_poblacion LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(mexico_clave_unica_de_registro_de_poblacion STATIC src/mexico_clave_unica_de_registro_de_poblacion.c)
target_include_directories(mexico_clave_unica_de_registro_de_poblacion PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(mexico_clave_unica_de_registro_de_poblacion PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_mexico_clave_unica_de_registro_de_poblacion tests/test_mexico_clave_unica_de_registro_de_poblacion.c)
  target_link_libraries(test_mexico_clave_unica_de_registro_de_poblacion PRIVATE mexico_clave_unica_de_registro_de_poblacion)
  if(NOT MSVC)
    target_compile_options(test_mexico_clave_unica_de_registro_de_poblacion PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_mexico_clave_unica_de_registro_de_poblacion COMMAND test_mexico_clave_unica_de_registro_de_poblacion)
endif()
