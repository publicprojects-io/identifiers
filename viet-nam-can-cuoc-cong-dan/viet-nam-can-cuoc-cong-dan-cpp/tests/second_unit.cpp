// A second translation unit that includes the header. The test program links it with
// test_viet_nam_can_cuoc_cong_dan.cpp, which proves that every function in the header is inline: a function that
// is not would be defined twice and fail to link.

#include <publicprojects/viet_nam_can_cuoc_cong_dan.hpp>

#include <string_view>

bool second_unit_is_valid(std::string_view value);

bool second_unit_is_valid(std::string_view value) {
    return publicprojects::viet_nam_can_cuoc_cong_dan::is_valid(value);
}
