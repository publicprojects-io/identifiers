cmake_minimum_required(VERSION 3.16)

project(portugal_numero_de_identificacao_fiscal
  VERSION 0.1.0
  DESCRIPTION "Validate the Tax Identification Number (NIF) of Portugal"
  HOMEPAGE_URL "https://github.com/publicprojects-io/portugal-numero-de-identificacao-fiscal/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::portugal_numero_de_identificacao_fiscal to get the include path and C++17.
add_library(portugal_numero_de_identificacao_fiscal INTERFACE)
add_library(publicprojects::portugal_numero_de_identificacao_fiscal ALIAS portugal_numero_de_identificacao_fiscal)
target_include_directories(portugal_numero_de_identificacao_fiscal INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(portugal_numero_de_identificacao_fiscal INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(portugal_numero_de_identificacao_fiscal CONFIG REQUIRED) provides publicprojects::portugal_numero_de_identificacao_fiscal.
install(TARGETS portugal_numero_de_identificacao_fiscal EXPORT portugal_numero_de_identificacao_fiscal-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT portugal_numero_de_identificacao_fiscal-targets
  FILE portugal_numero_de_identificacao_fiscalConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/portugal_numero_de_identificacao_fiscal)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_portugal_numero_de_identificacao_fiscal tests/test_portugal_numero_de_identificacao_fiscal.cpp tests/second_unit.cpp)
    target_link_libraries(test_portugal_numero_de_identificacao_fiscal PRIVATE publicprojects::portugal_numero_de_identificacao_fiscal)
    set_target_properties(test_portugal_numero_de_identificacao_fiscal PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_portugal_numero_de_identificacao_fiscal PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_portugal_numero_de_identificacao_fiscal PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_portugal_numero_de_identificacao_fiscal COMMAND test_portugal_numero_de_identificacao_fiscal)
  endif()
endif()
