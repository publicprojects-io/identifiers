// A second translation unit that includes the header. The test program links it with
// test_tuaisceart_eireann_health_and_care_number.cpp, which proves that every function in the header is inline: a function that
// is not would be defined twice and fail to link.

#include <publicprojects/tuaisceart_eireann_health_and_care_number.hpp>

#include <string_view>

bool second_unit_is_valid(std::string_view value);

bool second_unit_is_valid(std::string_view value) {
    return publicprojects::tuaisceart_eireann_health_and_care_number::is_valid(value);
}
