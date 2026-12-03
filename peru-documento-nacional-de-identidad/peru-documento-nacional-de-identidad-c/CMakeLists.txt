# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(peru_documento_nacional_de_identidad LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(peru_documento_nacional_de_identidad STATIC src/peru_documento_nacional_de_identidad.c)
target_include_directories(peru_documento_nacional_de_identidad PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(peru_documento_nacional_de_identidad PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_peru_documento_nacional_de_identidad tests/test_peru_documento_nacional_de_identidad.c)
  target_link_libraries(test_peru_documento_nacional_de_identidad PRIVATE peru_documento_nacional_de_identidad)
  if(NOT MSVC)
    target_compile_options(test_peru_documento_nacional_de_identidad PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_peru_documento_nacional_de_identidad COMMAND test_peru_documento_nacional_de_identidad)
endif()
