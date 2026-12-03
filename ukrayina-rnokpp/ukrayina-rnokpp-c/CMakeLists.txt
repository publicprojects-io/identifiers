# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(ukrayina_rnokpp LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(ukrayina_rnokpp STATIC src/ukrayina_rnokpp.c)
target_include_directories(ukrayina_rnokpp PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(ukrayina_rnokpp PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_ukrayina_rnokpp tests/test_ukrayina_rnokpp.c)
  target_link_libraries(test_ukrayina_rnokpp PRIVATE ukrayina_rnokpp)
  if(NOT MSVC)
    target_compile_options(test_ukrayina_rnokpp PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_ukrayina_rnokpp COMMAND test_ukrayina_rnokpp)
endif()
