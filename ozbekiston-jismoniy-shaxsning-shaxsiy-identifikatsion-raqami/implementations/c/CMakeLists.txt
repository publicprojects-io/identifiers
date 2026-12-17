# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami STATIC src/ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.c)
target_include_directories(ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami tests/test_ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.c)
  target_link_libraries(test_ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami PRIVATE ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami)
  if(NOT MSVC)
    target_compile_options(test_ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami COMMAND test_ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami)
endif()
