cmake_minimum_required(VERSION 3.16)

project(ellada_dematerialised_securities_system
  VERSION 0.1.0
  DESCRIPTION "Validate the Dematerialised Securities System (DSS) Investor Share Code of Greece"
  HOMEPAGE_URL "https://github.com/publicprojects-io/ellada-dematerialised-securities-system/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::ellada_dematerialised_securities_system to get the include path and C++17.
add_library(ellada_dematerialised_securities_system INTERFACE)
add_library(publicprojects::ellada_dematerialised_securities_system ALIAS ellada_dematerialised_securities_system)
target_include_directories(ellada_dematerialised_securities_system INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(ellada_dematerialised_securities_system INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(ellada_dematerialised_securities_system CONFIG REQUIRED) provides publicprojects::ellada_dematerialised_securities_system.
install(TARGETS ellada_dematerialised_securities_system EXPORT ellada_dematerialised_securities_system-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT ellada_dematerialised_securities_system-targets
  FILE ellada_dematerialised_securities_systemConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/ellada_dematerialised_securities_system)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_ellada_dematerialised_securities_system tests/test_ellada_dematerialised_securities_system.cpp tests/second_unit.cpp)
    target_link_libraries(test_ellada_dematerialised_securities_system PRIVATE publicprojects::ellada_dematerialised_securities_system)
    set_target_properties(test_ellada_dematerialised_securities_system PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_ellada_dematerialised_securities_system PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_ellada_dematerialised_securities_system PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_ellada_dematerialised_securities_system COMMAND test_ellada_dematerialised_securities_system)
  endif()
endif()
