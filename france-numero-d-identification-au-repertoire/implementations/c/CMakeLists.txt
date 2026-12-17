# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(france_numero_d_identification_au_repertoire LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(france_numero_d_identification_au_repertoire STATIC src/france_numero_d_identification_au_repertoire.c)
target_include_directories(france_numero_d_identification_au_repertoire PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(france_numero_d_identification_au_repertoire PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_france_numero_d_identification_au_repertoire tests/test_france_numero_d_identification_au_repertoire.c)
  target_link_libraries(test_france_numero_d_identification_au_repertoire PRIVATE france_numero_d_identification_au_repertoire)
  if(NOT MSVC)
    target_compile_options(test_france_numero_d_identification_au_repertoire PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_france_numero_d_identification_au_repertoire COMMAND test_france_numero_d_identification_au_repertoire)
endif()
