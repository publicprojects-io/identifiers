cmake_minimum_required(VERSION 3.16)

project(viet_nam_can_cuoc_cong_dan
  VERSION 0.1.1
  DESCRIPTION "Validate the Citizen Identification Number (CCCD) of Viet Nam"
  HOMEPAGE_URL "https://github.com/publicprojects-io/viet-nam-can-cuoc-cong-dan/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::viet_nam_can_cuoc_cong_dan to get the include path and C++17.
add_library(viet_nam_can_cuoc_cong_dan INTERFACE)
add_library(publicprojects::viet_nam_can_cuoc_cong_dan ALIAS viet_nam_can_cuoc_cong_dan)
target_include_directories(viet_nam_can_cuoc_cong_dan INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(viet_nam_can_cuoc_cong_dan INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(viet_nam_can_cuoc_cong_dan CONFIG REQUIRED) provides publicprojects::viet_nam_can_cuoc_cong_dan.
install(TARGETS viet_nam_can_cuoc_cong_dan EXPORT viet_nam_can_cuoc_cong_dan-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT viet_nam_can_cuoc_cong_dan-targets
  FILE viet_nam_can_cuoc_cong_danConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/viet_nam_can_cuoc_cong_dan)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_viet_nam_can_cuoc_cong_dan tests/test_viet_nam_can_cuoc_cong_dan.cpp tests/second_unit.cpp)
    target_link_libraries(test_viet_nam_can_cuoc_cong_dan PRIVATE publicprojects::viet_nam_can_cuoc_cong_dan)
    set_target_properties(test_viet_nam_can_cuoc_cong_dan PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_viet_nam_can_cuoc_cong_dan PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_viet_nam_can_cuoc_cong_dan PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_viet_nam_can_cuoc_cong_dan COMMAND test_viet_nam_can_cuoc_cong_dan)
  endif()
endif()
