// A second translation unit that includes the header. The test program links it with
// test_belgique_numero_de_registre_national.cpp, which proves that every function in the header is inline: a function that
// is not would be defined twice and fail to link.

#include <publicprojects/belgique_numero_de_registre_national.hpp>

#include <string_view>

bool second_unit_is_valid(std::string_view value);

bool second_unit_is_valid(std::string_view value) {
    return publicprojects::belgique_numero_de_registre_national::is_valid(value);
}
