# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(qazaqstan_zheke_saikestendiru_nomiri LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(qazaqstan_zheke_saikestendiru_nomiri STATIC src/qazaqstan_zheke_saikestendiru_nomiri.c)
target_include_directories(qazaqstan_zheke_saikestendiru_nomiri PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(qazaqstan_zheke_saikestendiru_nomiri PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_qazaqstan_zheke_saikestendiru_nomiri tests/test_qazaqstan_zheke_saikestendiru_nomiri.c)
  target_link_libraries(test_qazaqstan_zheke_saikestendiru_nomiri PRIVATE qazaqstan_zheke_saikestendiru_nomiri)
  if(NOT MSVC)
    target_compile_options(test_qazaqstan_zheke_saikestendiru_nomiri PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_qazaqstan_zheke_saikestendiru_nomiri COMMAND test_qazaqstan_zheke_saikestendiru_nomiri)
endif()
