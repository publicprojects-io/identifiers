// A second translation unit that includes the header. The test program links it with
// test_espana_codigo_de_identificacion_fiscal.cpp, which proves that every function in the header is inline: a function that
// is not would be defined twice and fail to link.

#include <publicprojects/espana_codigo_de_identificacion_fiscal.hpp>

#include <string_view>

bool second_unit_is_valid(std::string_view value);

bool second_unit_is_valid(std::string_view value) {
    return publicprojects::espana_codigo_de_identificacion_fiscal::is_valid(value);
}
