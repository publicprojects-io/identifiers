cmake_minimum_required(VERSION 3.16)

project(italia_codice_fiscale
  VERSION 0.1.1
  DESCRIPTION "Validate the Italian Fiscal Code (CF) of Italy"
  HOMEPAGE_URL "https://github.com/publicprojects-io/italia-codice-fiscale/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::italia_codice_fiscale to get the include path and C++17.
add_library(italia_codice_fiscale INTERFACE)
add_library(publicprojects::italia_codice_fiscale ALIAS italia_codice_fiscale)
target_include_directories(italia_codice_fiscale INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(italia_codice_fiscale INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(italia_codice_fiscale CONFIG REQUIRED) provides publicprojects::italia_codice_fiscale.
install(TARGETS italia_codice_fiscale EXPORT italia_codice_fiscale-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT italia_codice_fiscale-targets
  FILE italia_codice_fiscaleConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/italia_codice_fiscale)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_italia_codice_fiscale tests/test_italia_codice_fiscale.cpp tests/second_unit.cpp)
    target_link_libraries(test_italia_codice_fiscale PRIVATE publicprojects::italia_codice_fiscale)
    set_target_properties(test_italia_codice_fiscale PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_italia_codice_fiscale PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_italia_codice_fiscale PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_italia_codice_fiscale COMMAND test_italia_codice_fiscale)
  endif()
endif()
