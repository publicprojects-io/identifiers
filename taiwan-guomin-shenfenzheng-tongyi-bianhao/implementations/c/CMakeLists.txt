# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(taiwan_guomin_shenfenzheng_tongyi_bianhao LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(taiwan_guomin_shenfenzheng_tongyi_bianhao STATIC src/taiwan_guomin_shenfenzheng_tongyi_bianhao.c)
target_include_directories(taiwan_guomin_shenfenzheng_tongyi_bianhao PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(taiwan_guomin_shenfenzheng_tongyi_bianhao PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_taiwan_guomin_shenfenzheng_tongyi_bianhao tests/test_taiwan_guomin_shenfenzheng_tongyi_bianhao.c)
  target_link_libraries(test_taiwan_guomin_shenfenzheng_tongyi_bianhao PRIVATE taiwan_guomin_shenfenzheng_tongyi_bianhao)
  if(NOT MSVC)
    target_compile_options(test_taiwan_guomin_shenfenzheng_tongyi_bianhao PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_taiwan_guomin_shenfenzheng_tongyi_bianhao COMMAND test_taiwan_guomin_shenfenzheng_tongyi_bianhao)
endif()
