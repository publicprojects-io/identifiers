# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(kyrgyzstan_zheke_identifikatsiyalyk_nomer LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(kyrgyzstan_zheke_identifikatsiyalyk_nomer STATIC src/kyrgyzstan_zheke_identifikatsiyalyk_nomer.c)
target_include_directories(kyrgyzstan_zheke_identifikatsiyalyk_nomer PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(kyrgyzstan_zheke_identifikatsiyalyk_nomer PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_kyrgyzstan_zheke_identifikatsiyalyk_nomer tests/test_kyrgyzstan_zheke_identifikatsiyalyk_nomer.c)
  target_link_libraries(test_kyrgyzstan_zheke_identifikatsiyalyk_nomer PRIVATE kyrgyzstan_zheke_identifikatsiyalyk_nomer)
  if(NOT MSVC)
    target_compile_options(test_kyrgyzstan_zheke_identifikatsiyalyk_nomer PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_kyrgyzstan_zheke_identifikatsiyalyk_nomer COMMAND test_kyrgyzstan_zheke_identifikatsiyalyk_nomer)
endif()
