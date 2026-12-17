# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(united_states_social_security_number LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(united_states_social_security_number STATIC src/united_states_social_security_number.c)
target_include_directories(united_states_social_security_number PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(united_states_social_security_number PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_united_states_social_security_number tests/test_united_states_social_security_number.c)
  target_link_libraries(test_united_states_social_security_number PRIVATE united_states_social_security_number)
  if(NOT MSVC)
    target_compile_options(test_united_states_social_security_number PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_united_states_social_security_number COMMAND test_united_states_social_security_number)
endif()
