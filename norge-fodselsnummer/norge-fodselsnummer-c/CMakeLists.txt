# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(norge_fodselsnummer LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(norge_fodselsnummer STATIC src/norge_fodselsnummer.c)
target_include_directories(norge_fodselsnummer PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(norge_fodselsnummer PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_norge_fodselsnummer tests/test_norge_fodselsnummer.c)
  target_link_libraries(test_norge_fodselsnummer PRIVATE norge_fodselsnummer)
  if(NOT MSVC)
    target_compile_options(test_norge_fodselsnummer PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_norge_fodselsnummer COMMAND test_norge_fodselsnummer)
endif()
