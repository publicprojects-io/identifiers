# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(iran_kod_e_melli LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(iran_kod_e_melli STATIC src/iran_kod_e_melli.c)
target_include_directories(iran_kod_e_melli PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(iran_kod_e_melli PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_iran_kod_e_melli tests/test_iran_kod_e_melli.c)
  target_link_libraries(test_iran_kod_e_melli PRIVATE iran_kod_e_melli)
  if(NOT MSVC)
    target_compile_options(test_iran_kod_e_melli PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_iran_kod_e_melli COMMAND test_iran_kod_e_melli)
endif()
