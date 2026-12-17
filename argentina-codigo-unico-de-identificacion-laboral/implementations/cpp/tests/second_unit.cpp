// A second translation unit that includes the header. The test program links it with
// test_argentina_codigo_unico_de_identificacion_laboral.cpp, which proves that every function in the header is inline: a function that
// is not would be defined twice and fail to link.

#include <publicprojects/argentina_codigo_unico_de_identificacion_laboral.hpp>

#include <string_view>

bool second_unit_is_valid(std::string_view value);

bool second_unit_is_valid(std::string_view value) {
    return publicprojects::argentina_codigo_unico_de_identificacion_laboral::is_valid(value);
}
