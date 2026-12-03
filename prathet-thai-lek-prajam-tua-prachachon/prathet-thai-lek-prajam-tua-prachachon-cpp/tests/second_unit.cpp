// A second translation unit that includes the header. The test program links it with
// test_prathet_thai_lek_prajam_tua_prachachon.cpp, which proves that every function in the header is inline: a function that
// is not would be defined twice and fail to link.

#include <publicprojects/prathet_thai_lek_prajam_tua_prachachon.hpp>

#include <string_view>

bool second_unit_is_valid(std::string_view value);

bool second_unit_is_valid(std::string_view value) {
    return publicprojects::prathet_thai_lek_prajam_tua_prachachon::is_valid(value);
}
