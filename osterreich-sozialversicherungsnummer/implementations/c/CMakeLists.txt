# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(osterreich_sozialversicherungsnummer LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(osterreich_sozialversicherungsnummer STATIC src/osterreich_sozialversicherungsnummer.c)
target_include_directories(osterreich_sozialversicherungsnummer PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(osterreich_sozialversicherungsnummer PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_osterreich_sozialversicherungsnummer tests/test_osterreich_sozialversicherungsnummer.c)
  target_link_libraries(test_osterreich_sozialversicherungsnummer PRIVATE osterreich_sozialversicherungsnummer)
  if(NOT MSVC)
    target_compile_options(test_osterreich_sozialversicherungsnummer PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_osterreich_sozialversicherungsnummer COMMAND test_osterreich_sozialversicherungsnummer)
endif()
