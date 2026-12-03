# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(lietuva_asmens_kodas LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(lietuva_asmens_kodas STATIC src/lietuva_asmens_kodas.c)
target_include_directories(lietuva_asmens_kodas PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(lietuva_asmens_kodas PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_lietuva_asmens_kodas tests/test_lietuva_asmens_kodas.c)
  target_link_libraries(test_lietuva_asmens_kodas PRIVATE lietuva_asmens_kodas)
  if(NOT MSVC)
    target_compile_options(test_lietuva_asmens_kodas PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_lietuva_asmens_kodas COMMAND test_lietuva_asmens_kodas)
endif()
