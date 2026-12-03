# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(schweiz_ahv_nummer LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(schweiz_ahv_nummer STATIC src/schweiz_ahv_nummer.c)
target_include_directories(schweiz_ahv_nummer PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(schweiz_ahv_nummer PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_schweiz_ahv_nummer tests/test_schweiz_ahv_nummer.c)
  target_link_libraries(test_schweiz_ahv_nummer PRIVATE schweiz_ahv_nummer)
  if(NOT MSVC)
    target_compile_options(test_schweiz_ahv_nummer PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_schweiz_ahv_nummer COMMAND test_schweiz_ahv_nummer)
endif()
