# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(luxembourg_matricule LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(luxembourg_matricule STATIC src/luxembourg_matricule.c)
target_include_directories(luxembourg_matricule PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(luxembourg_matricule PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_luxembourg_matricule tests/test_luxembourg_matricule.c)
  target_link_libraries(test_luxembourg_matricule PRIVATE luxembourg_matricule)
  if(NOT MSVC)
    target_compile_options(test_luxembourg_matricule PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_luxembourg_matricule COMMAND test_luxembourg_matricule)
endif()
