# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi STATIC src/azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi.c)
target_include_directories(azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi tests/test_azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi.c)
  target_link_libraries(test_azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi PRIVATE azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi)
  if(NOT MSVC)
    target_compile_options(test_azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi COMMAND test_azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi)
endif()
