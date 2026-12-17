# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(italia_codice_fiscale LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(italia_codice_fiscale STATIC src/italia_codice_fiscale.c)
target_include_directories(italia_codice_fiscale PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(italia_codice_fiscale PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_italia_codice_fiscale tests/test_italia_codice_fiscale.c)
  target_link_libraries(test_italia_codice_fiscale PRIVATE italia_codice_fiscale)
  if(NOT MSVC)
    target_compile_options(test_italia_codice_fiscale PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_italia_codice_fiscale COMMAND test_italia_codice_fiscale)
endif()
