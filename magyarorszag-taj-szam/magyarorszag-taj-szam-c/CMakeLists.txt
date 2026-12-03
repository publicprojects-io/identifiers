# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(magyarorszag_taj_szam LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(magyarorszag_taj_szam STATIC src/magyarorszag_taj_szam.c)
target_include_directories(magyarorszag_taj_szam PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(magyarorszag_taj_szam PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_magyarorszag_taj_szam tests/test_magyarorszag_taj_szam.c)
  target_link_libraries(test_magyarorszag_taj_szam PRIVATE magyarorszag_taj_szam)
  if(NOT MSVC)
    target_compile_options(test_magyarorszag_taj_szam PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_magyarorszag_taj_szam COMMAND test_magyarorszag_taj_szam)
endif()
