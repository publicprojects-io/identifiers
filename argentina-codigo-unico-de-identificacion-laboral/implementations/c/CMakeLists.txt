# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(argentina_codigo_unico_de_identificacion_laboral LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(argentina_codigo_unico_de_identificacion_laboral STATIC src/argentina_codigo_unico_de_identificacion_laboral.c)
target_include_directories(argentina_codigo_unico_de_identificacion_laboral PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(argentina_codigo_unico_de_identificacion_laboral PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_argentina_codigo_unico_de_identificacion_laboral tests/test_argentina_codigo_unico_de_identificacion_laboral.c)
  target_link_libraries(test_argentina_codigo_unico_de_identificacion_laboral PRIVATE argentina_codigo_unico_de_identificacion_laboral)
  if(NOT MSVC)
    target_compile_options(test_argentina_codigo_unico_de_identificacion_laboral PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_argentina_codigo_unico_de_identificacion_laboral COMMAND test_argentina_codigo_unico_de_identificacion_laboral)
endif()
