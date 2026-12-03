# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(portugal_numero_de_identificacao_fiscal LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(portugal_numero_de_identificacao_fiscal STATIC src/portugal_numero_de_identificacao_fiscal.c)
target_include_directories(portugal_numero_de_identificacao_fiscal PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(portugal_numero_de_identificacao_fiscal PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_portugal_numero_de_identificacao_fiscal tests/test_portugal_numero_de_identificacao_fiscal.c)
  target_link_libraries(test_portugal_numero_de_identificacao_fiscal PRIVATE portugal_numero_de_identificacao_fiscal)
  if(NOT MSVC)
    target_compile_options(test_portugal_numero_de_identificacao_fiscal PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_portugal_numero_de_identificacao_fiscal COMMAND test_portugal_numero_de_identificacao_fiscal)
endif()
