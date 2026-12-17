# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(cymru_rhif_y_gwasanaeth_iechyd_gwladol LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(cymru_rhif_y_gwasanaeth_iechyd_gwladol STATIC src/cymru_rhif_y_gwasanaeth_iechyd_gwladol.c)
target_include_directories(cymru_rhif_y_gwasanaeth_iechyd_gwladol PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(cymru_rhif_y_gwasanaeth_iechyd_gwladol PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_cymru_rhif_y_gwasanaeth_iechyd_gwladol tests/test_cymru_rhif_y_gwasanaeth_iechyd_gwladol.c)
  target_link_libraries(test_cymru_rhif_y_gwasanaeth_iechyd_gwladol PRIVATE cymru_rhif_y_gwasanaeth_iechyd_gwladol)
  if(NOT MSVC)
    target_compile_options(test_cymru_rhif_y_gwasanaeth_iechyd_gwladol PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_cymru_rhif_y_gwasanaeth_iechyd_gwladol COMMAND test_cymru_rhif_y_gwasanaeth_iechyd_gwladol)
endif()
