# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(latvija_personas_kods LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(latvija_personas_kods STATIC src/latvija_personas_kods.c)
target_include_directories(latvija_personas_kods PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(latvija_personas_kods PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_latvija_personas_kods tests/test_latvija_personas_kods.c)
  target_link_libraries(test_latvija_personas_kods PRIVATE latvija_personas_kods)
  if(NOT MSVC)
    target_compile_options(test_latvija_personas_kods PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_latvija_personas_kods COMMAND test_latvija_personas_kods)
endif()
