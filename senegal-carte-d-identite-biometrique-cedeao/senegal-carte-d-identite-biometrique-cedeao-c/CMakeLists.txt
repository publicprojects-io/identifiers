# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(senegal_carte_d_identite_biometrique_cedeao LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(senegal_carte_d_identite_biometrique_cedeao STATIC src/senegal_carte_d_identite_biometrique_cedeao.c)
target_include_directories(senegal_carte_d_identite_biometrique_cedeao PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(senegal_carte_d_identite_biometrique_cedeao PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_senegal_carte_d_identite_biometrique_cedeao tests/test_senegal_carte_d_identite_biometrique_cedeao.c)
  target_link_libraries(test_senegal_carte_d_identite_biometrique_cedeao PRIVATE senegal_carte_d_identite_biometrique_cedeao)
  if(NOT MSVC)
    target_compile_options(test_senegal_carte_d_identite_biometrique_cedeao PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_senegal_carte_d_identite_biometrique_cedeao COMMAND test_senegal_carte_d_identite_biometrique_cedeao)
endif()
