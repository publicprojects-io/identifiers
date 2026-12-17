cmake_minimum_required(VERSION 3.16)

project(taiwan_guomin_shenfenzheng_tongyi_bianhao
  VERSION 0.1.0
  DESCRIPTION "Validate the National Identification Card Number of Taiwan"
  HOMEPAGE_URL "https://github.com/publicprojects-io/taiwan-guomin-shenfenzheng-tongyi-bianhao/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::taiwan_guomin_shenfenzheng_tongyi_bianhao to get the include path and C++17.
add_library(taiwan_guomin_shenfenzheng_tongyi_bianhao INTERFACE)
add_library(publicprojects::taiwan_guomin_shenfenzheng_tongyi_bianhao ALIAS taiwan_guomin_shenfenzheng_tongyi_bianhao)
target_include_directories(taiwan_guomin_shenfenzheng_tongyi_bianhao INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(taiwan_guomin_shenfenzheng_tongyi_bianhao INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(taiwan_guomin_shenfenzheng_tongyi_bianhao CONFIG REQUIRED) provides publicprojects::taiwan_guomin_shenfenzheng_tongyi_bianhao.
install(TARGETS taiwan_guomin_shenfenzheng_tongyi_bianhao EXPORT taiwan_guomin_shenfenzheng_tongyi_bianhao-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT taiwan_guomin_shenfenzheng_tongyi_bianhao-targets
  FILE taiwan_guomin_shenfenzheng_tongyi_bianhaoConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/taiwan_guomin_shenfenzheng_tongyi_bianhao)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_taiwan_guomin_shenfenzheng_tongyi_bianhao tests/test_taiwan_guomin_shenfenzheng_tongyi_bianhao.cpp tests/second_unit.cpp)
    target_link_libraries(test_taiwan_guomin_shenfenzheng_tongyi_bianhao PRIVATE publicprojects::taiwan_guomin_shenfenzheng_tongyi_bianhao)
    set_target_properties(test_taiwan_guomin_shenfenzheng_tongyi_bianhao PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_taiwan_guomin_shenfenzheng_tongyi_bianhao PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_taiwan_guomin_shenfenzheng_tongyi_bianhao PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_taiwan_guomin_shenfenzheng_tongyi_bianhao COMMAND test_taiwan_guomin_shenfenzheng_tongyi_bianhao)
  endif()
endif()
