cmake_minimum_required(VERSION 3.16)

project(senegal_carte_d_identite_biometrique_cedeao
  VERSION 0.1.1
  DESCRIPTION "Validate the ECOWAS Biometric Identity Card Number of Senegal"
  HOMEPAGE_URL "https://github.com/publicprojects-io/senegal-carte-d-identite-biometrique-cedeao/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::senegal_carte_d_identite_biometrique_cedeao to get the include path and C++17.
add_library(senegal_carte_d_identite_biometrique_cedeao INTERFACE)
add_library(publicprojects::senegal_carte_d_identite_biometrique_cedeao ALIAS senegal_carte_d_identite_biometrique_cedeao)
target_include_directories(senegal_carte_d_identite_biometrique_cedeao INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(senegal_carte_d_identite_biometrique_cedeao INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(senegal_carte_d_identite_biometrique_cedeao CONFIG REQUIRED) provides publicprojects::senegal_carte_d_identite_biometrique_cedeao.
install(TARGETS senegal_carte_d_identite_biometrique_cedeao EXPORT senegal_carte_d_identite_biometrique_cedeao-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT senegal_carte_d_identite_biometrique_cedeao-targets
  FILE senegal_carte_d_identite_biometrique_cedeaoConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/senegal_carte_d_identite_biometrique_cedeao)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_senegal_carte_d_identite_biometrique_cedeao tests/test_senegal_carte_d_identite_biometrique_cedeao.cpp tests/second_unit.cpp)
    target_link_libraries(test_senegal_carte_d_identite_biometrique_cedeao PRIVATE publicprojects::senegal_carte_d_identite_biometrique_cedeao)
    set_target_properties(test_senegal_carte_d_identite_biometrique_cedeao PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_senegal_carte_d_identite_biometrique_cedeao PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_senegal_carte_d_identite_biometrique_cedeao PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_senegal_carte_d_identite_biometrique_cedeao COMMAND test_senegal_carte_d_identite_biometrique_cedeao)
  endif()
endif()
