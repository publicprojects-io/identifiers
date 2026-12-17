# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(bharat_ayushman_bharat_health_account_number LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(bharat_ayushman_bharat_health_account_number STATIC src/bharat_ayushman_bharat_health_account_number.c)
target_include_directories(bharat_ayushman_bharat_health_account_number PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(bharat_ayushman_bharat_health_account_number PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_bharat_ayushman_bharat_health_account_number tests/test_bharat_ayushman_bharat_health_account_number.c)
  target_link_libraries(test_bharat_ayushman_bharat_health_account_number PRIVATE bharat_ayushman_bharat_health_account_number)
  if(NOT MSVC)
    target_compile_options(test_bharat_ayushman_bharat_health_account_number PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_bharat_ayushman_bharat_health_account_number COMMAND test_bharat_ayushman_bharat_health_account_number)
endif()
