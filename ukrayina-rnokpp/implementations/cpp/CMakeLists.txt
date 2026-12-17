cmake_minimum_required(VERSION 3.16)

project(ukrayina_rnokpp
  VERSION 0.1.1
  DESCRIPTION "Validate the Taxpayer Registration Card Number (RNOKPP) of Ukraine"
  HOMEPAGE_URL "https://github.com/publicprojects-io/ukrayina-rnokpp/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::ukrayina_rnokpp to get the include path and C++17.
add_library(ukrayina_rnokpp INTERFACE)
add_library(publicprojects::ukrayina_rnokpp ALIAS ukrayina_rnokpp)
target_include_directories(ukrayina_rnokpp INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(ukrayina_rnokpp INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(ukrayina_rnokpp CONFIG REQUIRED) provides publicprojects::ukrayina_rnokpp.
install(TARGETS ukrayina_rnokpp EXPORT ukrayina_rnokpp-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT ukrayina_rnokpp-targets
  FILE ukrayina_rnokppConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/ukrayina_rnokpp)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_ukrayina_rnokpp tests/test_ukrayina_rnokpp.cpp tests/second_unit.cpp)
    target_link_libraries(test_ukrayina_rnokpp PRIVATE publicprojects::ukrayina_rnokpp)
    set_target_properties(test_ukrayina_rnokpp PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_ukrayina_rnokpp PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_ukrayina_rnokpp PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_ukrayina_rnokpp COMMAND test_ukrayina_rnokpp)
  endif()
endif()
