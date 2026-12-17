# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(malaysia_kad_pengenalan LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(malaysia_kad_pengenalan STATIC src/malaysia_kad_pengenalan.c)
target_include_directories(malaysia_kad_pengenalan PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(malaysia_kad_pengenalan PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_malaysia_kad_pengenalan tests/test_malaysia_kad_pengenalan.c)
  target_link_libraries(test_malaysia_kad_pengenalan PRIVATE malaysia_kad_pengenalan)
  if(NOT MSVC)
    target_compile_options(test_malaysia_kad_pengenalan PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_malaysia_kad_pengenalan COMMAND test_malaysia_kad_pengenalan)
endif()
