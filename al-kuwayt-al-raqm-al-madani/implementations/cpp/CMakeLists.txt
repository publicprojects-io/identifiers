cmake_minimum_required(VERSION 3.16)

project(al_kuwayt_al_raqm_al_madani
  VERSION 0.1.1
  DESCRIPTION "Validate the Civil ID Number of Kuwait"
  HOMEPAGE_URL "https://github.com/publicprojects-io/al-kuwayt-al-raqm-al-madani/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::al_kuwayt_al_raqm_al_madani to get the include path and C++17.
add_library(al_kuwayt_al_raqm_al_madani INTERFACE)
add_library(publicprojects::al_kuwayt_al_raqm_al_madani ALIAS al_kuwayt_al_raqm_al_madani)
target_include_directories(al_kuwayt_al_raqm_al_madani INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(al_kuwayt_al_raqm_al_madani INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(al_kuwayt_al_raqm_al_madani CONFIG REQUIRED) provides publicprojects::al_kuwayt_al_raqm_al_madani.
install(TARGETS al_kuwayt_al_raqm_al_madani EXPORT al_kuwayt_al_raqm_al_madani-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT al_kuwayt_al_raqm_al_madani-targets
  FILE al_kuwayt_al_raqm_al_madaniConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/al_kuwayt_al_raqm_al_madani)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_al_kuwayt_al_raqm_al_madani tests/test_al_kuwayt_al_raqm_al_madani.cpp tests/second_unit.cpp)
    target_link_libraries(test_al_kuwayt_al_raqm_al_madani PRIVATE publicprojects::al_kuwayt_al_raqm_al_madani)
    set_target_properties(test_al_kuwayt_al_raqm_al_madani PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_al_kuwayt_al_raqm_al_madani PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_al_kuwayt_al_raqm_al_madani PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_al_kuwayt_al_raqm_al_madani COMMAND test_al_kuwayt_al_raqm_al_madani)
  endif()
endif()
