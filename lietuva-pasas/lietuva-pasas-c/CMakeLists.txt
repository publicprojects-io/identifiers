# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(lietuva_pasas LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(lietuva_pasas STATIC src/lietuva_pasas.c)
target_include_directories(lietuva_pasas PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(lietuva_pasas PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_lietuva_pasas tests/test_lietuva_pasas.c)
  target_link_libraries(test_lietuva_pasas PRIVATE lietuva_pasas)
  if(NOT MSVC)
    target_compile_options(test_lietuva_pasas PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_lietuva_pasas COMMAND test_lietuva_pasas)
endif()
