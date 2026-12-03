# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(cesko_rodne_cislo LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(cesko_rodne_cislo STATIC src/cesko_rodne_cislo.c)
target_include_directories(cesko_rodne_cislo PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(cesko_rodne_cislo PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_cesko_rodne_cislo tests/test_cesko_rodne_cislo.c)
  target_link_libraries(test_cesko_rodne_cislo PRIVATE cesko_rodne_cislo)
  if(NOT MSVC)
    target_compile_options(test_cesko_rodne_cislo PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_cesko_rodne_cislo COMMAND test_cesko_rodne_cislo)
endif()
