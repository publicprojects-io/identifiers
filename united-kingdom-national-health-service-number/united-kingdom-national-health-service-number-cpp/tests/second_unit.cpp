// A second translation unit that includes the header. The test program links it with
// test_united_kingdom_national_health_service_number.cpp, which proves that every function in the header is inline: a function that
// is not would be defined twice and fail to link.

#include <publicprojects/united_kingdom_national_health_service_number.hpp>

#include <string_view>

bool second_unit_is_valid(std::string_view value);

bool second_unit_is_valid(std::string_view value) {
    return publicprojects::united_kingdom_national_health_service_number::is_valid(value);
}
