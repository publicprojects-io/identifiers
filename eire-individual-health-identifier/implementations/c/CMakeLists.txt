# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(eire_individual_health_identifier LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(eire_individual_health_identifier STATIC src/eire_individual_health_identifier.c)
target_include_directories(eire_individual_health_identifier PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(eire_individual_health_identifier PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_eire_individual_health_identifier tests/test_eire_individual_health_identifier.c)
  target_link_libraries(test_eire_individual_health_identifier PRIVATE eire_individual_health_identifier)
  if(NOT MSVC)
    target_compile_options(test_eire_individual_health_identifier PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_eire_individual_health_identifier COMMAND test_eire_individual_health_identifier)
endif()
