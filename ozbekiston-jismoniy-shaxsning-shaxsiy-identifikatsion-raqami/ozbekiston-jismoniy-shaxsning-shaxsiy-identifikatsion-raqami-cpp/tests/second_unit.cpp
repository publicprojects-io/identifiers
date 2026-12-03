// A second translation unit that includes the header. The test program links it with
// test_ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.cpp, which proves that every function in the header is inline: a function that
// is not would be defined twice and fail to link.

#include <publicprojects/ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.hpp>

#include <string_view>

bool second_unit_is_valid(std::string_view value);

bool second_unit_is_valid(std::string_view value) {
    return publicprojects::ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami::is_valid(value);
}
