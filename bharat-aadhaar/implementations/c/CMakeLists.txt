# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(bharat_aadhaar LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(bharat_aadhaar STATIC src/bharat_aadhaar.c)
target_include_directories(bharat_aadhaar PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(bharat_aadhaar PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_bharat_aadhaar tests/test_bharat_aadhaar.c)
  target_link_libraries(test_bharat_aadhaar PRIVATE bharat_aadhaar)
  if(NOT MSVC)
    target_compile_options(test_bharat_aadhaar PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_bharat_aadhaar COMMAND test_bharat_aadhaar)
endif()
