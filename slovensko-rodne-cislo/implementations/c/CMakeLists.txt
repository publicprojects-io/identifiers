# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(slovensko_rodne_cislo LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(slovensko_rodne_cislo STATIC src/slovensko_rodne_cislo.c)
target_include_directories(slovensko_rodne_cislo PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(slovensko_rodne_cislo PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_slovensko_rodne_cislo tests/test_slovensko_rodne_cislo.c)
  target_link_libraries(test_slovensko_rodne_cislo PRIVATE slovensko_rodne_cislo)
  if(NOT MSVC)
    target_compile_options(test_slovensko_rodne_cislo PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_slovensko_rodne_cislo COMMAND test_slovensko_rodne_cislo)
endif()
