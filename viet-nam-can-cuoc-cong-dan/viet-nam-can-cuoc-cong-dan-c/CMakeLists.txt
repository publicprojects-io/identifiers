# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(viet_nam_can_cuoc_cong_dan LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(viet_nam_can_cuoc_cong_dan STATIC src/viet_nam_can_cuoc_cong_dan.c)
target_include_directories(viet_nam_can_cuoc_cong_dan PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(viet_nam_can_cuoc_cong_dan PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_viet_nam_can_cuoc_cong_dan tests/test_viet_nam_can_cuoc_cong_dan.c)
  target_link_libraries(test_viet_nam_can_cuoc_cong_dan PRIVATE viet_nam_can_cuoc_cong_dan)
  if(NOT MSVC)
    target_compile_options(test_viet_nam_can_cuoc_cong_dan PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_viet_nam_can_cuoc_cong_dan COMMAND test_viet_nam_can_cuoc_cong_dan)
endif()
