// A second translation unit that includes the header. The test program links it with
// test_mexico_clave_unica_de_registro_de_poblacion.cpp, which proves that every function in the header is inline: a function that
// is not would be defined twice and fail to link.

#include <publicprojects/mexico_clave_unica_de_registro_de_poblacion.hpp>

#include <string_view>

bool second_unit_is_valid(std::string_view value);

bool second_unit_is_valid(std::string_view value) {
    return publicprojects::mexico_clave_unica_de_registro_de_poblacion::is_valid(value);
}
