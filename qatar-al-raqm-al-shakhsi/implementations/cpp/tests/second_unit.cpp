// A second translation unit that includes the header. The test program links it with
// test_qatar_al_raqm_al_shakhsi.cpp, which proves that every function in the header is inline: a function that
// is not would be defined twice and fail to link.

#include <publicprojects/qatar_al_raqm_al_shakhsi.hpp>

#include <string_view>

bool second_unit_is_valid(std::string_view value);

bool second_unit_is_valid(std::string_view value) {
    return publicprojects::qatar_al_raqm_al_shakhsi::is_valid(value);
}
