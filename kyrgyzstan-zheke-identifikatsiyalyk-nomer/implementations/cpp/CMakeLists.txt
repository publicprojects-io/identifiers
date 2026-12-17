cmake_minimum_required(VERSION 3.16)

project(kyrgyzstan_zheke_identifikatsiyalyk_nomer
  VERSION 0.1.1
  DESCRIPTION "Validate the Personal Identification Number (PIN) of Kyrgyzstan"
  HOMEPAGE_URL "https://github.com/publicprojects-io/kyrgyzstan-zheke-identifikatsiyalyk-nomer/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::kyrgyzstan_zheke_identifikatsiyalyk_nomer to get the include path and C++17.
add_library(kyrgyzstan_zheke_identifikatsiyalyk_nomer INTERFACE)
add_library(publicprojects::kyrgyzstan_zheke_identifikatsiyalyk_nomer ALIAS kyrgyzstan_zheke_identifikatsiyalyk_nomer)
target_include_directories(kyrgyzstan_zheke_identifikatsiyalyk_nomer INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(kyrgyzstan_zheke_identifikatsiyalyk_nomer INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(kyrgyzstan_zheke_identifikatsiyalyk_nomer CONFIG REQUIRED) provides publicprojects::kyrgyzstan_zheke_identifikatsiyalyk_nomer.
install(TARGETS kyrgyzstan_zheke_identifikatsiyalyk_nomer EXPORT kyrgyzstan_zheke_identifikatsiyalyk_nomer-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT kyrgyzstan_zheke_identifikatsiyalyk_nomer-targets
  FILE kyrgyzstan_zheke_identifikatsiyalyk_nomerConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/kyrgyzstan_zheke_identifikatsiyalyk_nomer)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_kyrgyzstan_zheke_identifikatsiyalyk_nomer tests/test_kyrgyzstan_zheke_identifikatsiyalyk_nomer.cpp tests/second_unit.cpp)
    target_link_libraries(test_kyrgyzstan_zheke_identifikatsiyalyk_nomer PRIVATE publicprojects::kyrgyzstan_zheke_identifikatsiyalyk_nomer)
    set_target_properties(test_kyrgyzstan_zheke_identifikatsiyalyk_nomer PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_kyrgyzstan_zheke_identifikatsiyalyk_nomer PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_kyrgyzstan_zheke_identifikatsiyalyk_nomer PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_kyrgyzstan_zheke_identifikatsiyalyk_nomer COMMAND test_kyrgyzstan_zheke_identifikatsiyalyk_nomer)
  endif()
endif()
