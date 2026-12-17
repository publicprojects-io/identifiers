# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(mongol_registriin_dugaar LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(mongol_registriin_dugaar STATIC src/mongol_registriin_dugaar.c)
target_include_directories(mongol_registriin_dugaar PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(mongol_registriin_dugaar PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_mongol_registriin_dugaar tests/test_mongol_registriin_dugaar.c)
  target_link_libraries(test_mongol_registriin_dugaar PRIVATE mongol_registriin_dugaar)
  if(NOT MSVC)
    target_compile_options(test_mongol_registriin_dugaar PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_mongol_registriin_dugaar COMMAND test_mongol_registriin_dugaar)
endif()
