# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(australia_individual_healthcare_identifier LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(australia_individual_healthcare_identifier STATIC src/australia_individual_healthcare_identifier.c)
target_include_directories(australia_individual_healthcare_identifier PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(australia_individual_healthcare_identifier PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_australia_individual_healthcare_identifier tests/test_australia_individual_healthcare_identifier.c)
  target_link_libraries(test_australia_individual_healthcare_identifier PRIVATE australia_individual_healthcare_identifier)
  if(NOT MSVC)
    target_compile_options(test_australia_individual_healthcare_identifier PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_australia_individual_healthcare_identifier COMMAND test_australia_individual_healthcare_identifier)
endif()
