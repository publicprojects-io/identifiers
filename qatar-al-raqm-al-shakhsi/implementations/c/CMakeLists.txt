# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(qatar_al_raqm_al_shakhsi LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(qatar_al_raqm_al_shakhsi STATIC src/qatar_al_raqm_al_shakhsi.c)
target_include_directories(qatar_al_raqm_al_shakhsi PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(qatar_al_raqm_al_shakhsi PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_qatar_al_raqm_al_shakhsi tests/test_qatar_al_raqm_al_shakhsi.c)
  target_link_libraries(test_qatar_al_raqm_al_shakhsi PRIVATE qatar_al_raqm_al_shakhsi)
  if(NOT MSVC)
    target_compile_options(test_qatar_al_raqm_al_shakhsi PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_qatar_al_raqm_al_shakhsi COMMAND test_qatar_al_raqm_al_shakhsi)
endif()
