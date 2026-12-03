# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(espana_codigo_de_identificacion_fiscal LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(espana_codigo_de_identificacion_fiscal STATIC src/espana_codigo_de_identificacion_fiscal.c)
target_include_directories(espana_codigo_de_identificacion_fiscal PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(espana_codigo_de_identificacion_fiscal PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_espana_codigo_de_identificacion_fiscal tests/test_espana_codigo_de_identificacion_fiscal.c)
  target_link_libraries(test_espana_codigo_de_identificacion_fiscal PRIVATE espana_codigo_de_identificacion_fiscal)
  if(NOT MSVC)
    target_compile_options(test_espana_codigo_de_identificacion_fiscal PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_espana_codigo_de_identificacion_fiscal COMMAND test_espana_codigo_de_identificacion_fiscal)
endif()
