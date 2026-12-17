# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(belgique_numero_de_registre_national LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(belgique_numero_de_registre_national STATIC src/belgique_numero_de_registre_national.c)
target_include_directories(belgique_numero_de_registre_national PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(belgique_numero_de_registre_national PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_belgique_numero_de_registre_national tests/test_belgique_numero_de_registre_national.c)
  target_link_libraries(test_belgique_numero_de_registre_national PRIVATE belgique_numero_de_registre_national)
  if(NOT MSVC)
    target_compile_options(test_belgique_numero_de_registre_national PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_belgique_numero_de_registre_national COMMAND test_belgique_numero_de_registre_national)
endif()
