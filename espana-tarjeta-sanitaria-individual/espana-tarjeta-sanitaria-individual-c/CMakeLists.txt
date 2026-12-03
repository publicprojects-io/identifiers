# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(espana_tarjeta_sanitaria_individual LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(espana_tarjeta_sanitaria_individual STATIC src/espana_tarjeta_sanitaria_individual.c)
target_include_directories(espana_tarjeta_sanitaria_individual PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(espana_tarjeta_sanitaria_individual PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_espana_tarjeta_sanitaria_individual tests/test_espana_tarjeta_sanitaria_individual.c)
  target_link_libraries(test_espana_tarjeta_sanitaria_individual PRIVATE espana_tarjeta_sanitaria_individual)
  if(NOT MSVC)
    target_compile_options(test_espana_tarjeta_sanitaria_individual PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_espana_tarjeta_sanitaria_individual COMMAND test_espana_tarjeta_sanitaria_individual)
endif()
