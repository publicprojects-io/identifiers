# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(tuaisceart_eireann_health_and_care_number LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(tuaisceart_eireann_health_and_care_number STATIC src/tuaisceart_eireann_health_and_care_number.c)
target_include_directories(tuaisceart_eireann_health_and_care_number PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(tuaisceart_eireann_health_and_care_number PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_tuaisceart_eireann_health_and_care_number tests/test_tuaisceart_eireann_health_and_care_number.c)
  target_link_libraries(test_tuaisceart_eireann_health_and_care_number PRIVATE tuaisceart_eireann_health_and_care_number)
  if(NOT MSVC)
    target_compile_options(test_tuaisceart_eireann_health_and_care_number PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_tuaisceart_eireann_health_and_care_number COMMAND test_tuaisceart_eireann_health_and_care_number)
endif()
