# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(ellada_dematerialised_securities_system LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(ellada_dematerialised_securities_system STATIC src/ellada_dematerialised_securities_system.c)
target_include_directories(ellada_dematerialised_securities_system PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(ellada_dematerialised_securities_system PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_ellada_dematerialised_securities_system tests/test_ellada_dematerialised_securities_system.c)
  target_link_libraries(test_ellada_dematerialised_securities_system PRIVATE ellada_dematerialised_securities_system)
  if(NOT MSVC)
    target_compile_options(test_ellada_dematerialised_securities_system PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_ellada_dematerialised_securities_system COMMAND test_ellada_dematerialised_securities_system)
endif()
