# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(slovensko_pas LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(slovensko_pas STATIC src/slovensko_pas.c)
target_include_directories(slovensko_pas PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(slovensko_pas PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_slovensko_pas tests/test_slovensko_pas.c)
  target_link_libraries(test_slovensko_pas PRIVATE slovensko_pas)
  if(NOT MSVC)
    target_compile_options(test_slovensko_pas PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_slovensko_pas COMMAND test_slovensko_pas)
endif()
