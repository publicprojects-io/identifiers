// A second translation unit that includes the header. The test program links it with
// test_australia_individual_healthcare_identifier.cpp, which proves that every function in the header is inline: a function that
// is not would be defined twice and fail to link.

#include <publicprojects/australia_individual_healthcare_identifier.hpp>

#include <string_view>

bool second_unit_is_valid(std::string_view value);

bool second_unit_is_valid(std::string_view value) {
    return publicprojects::australia_individual_healthcare_identifier::is_valid(value);
}
