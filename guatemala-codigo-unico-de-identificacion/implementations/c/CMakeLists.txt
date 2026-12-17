# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(guatemala_codigo_unico_de_identificacion LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(guatemala_codigo_unico_de_identificacion STATIC src/guatemala_codigo_unico_de_identificacion.c)
target_include_directories(guatemala_codigo_unico_de_identificacion PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(guatemala_codigo_unico_de_identificacion PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_guatemala_codigo_unico_de_identificacion tests/test_guatemala_codigo_unico_de_identificacion.c)
  target_link_libraries(test_guatemala_codigo_unico_de_identificacion PRIVATE guatemala_codigo_unico_de_identificacion)
  if(NOT MSVC)
    target_compile_options(test_guatemala_codigo_unico_de_identificacion PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_guatemala_codigo_unico_de_identificacion COMMAND test_guatemala_codigo_unico_de_identificacion)
endif()
