# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(yisrael_teudat_zehut LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(yisrael_teudat_zehut STATIC src/yisrael_teudat_zehut.c)
target_include_directories(yisrael_teudat_zehut PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(yisrael_teudat_zehut PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_yisrael_teudat_zehut tests/test_yisrael_teudat_zehut.c)
  target_link_libraries(test_yisrael_teudat_zehut PRIVATE yisrael_teudat_zehut)
  if(NOT MSVC)
    target_compile_options(test_yisrael_teudat_zehut PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_yisrael_teudat_zehut COMMAND test_yisrael_teudat_zehut)
endif()
