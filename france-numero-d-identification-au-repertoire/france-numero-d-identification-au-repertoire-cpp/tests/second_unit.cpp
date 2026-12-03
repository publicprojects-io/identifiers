// A second translation unit that includes the header. The test program links it with
// test_france_numero_d_identification_au_repertoire.cpp, which proves that every function in the header is inline: a function that
// is not would be defined twice and fail to link.

#include <publicprojects/france_numero_d_identification_au_repertoire.hpp>

#include <string_view>

bool second_unit_is_valid(std::string_view value);

bool second_unit_is_valid(std::string_view value) {
    return publicprojects::france_numero_d_identification_au_repertoire::is_valid(value);
}
