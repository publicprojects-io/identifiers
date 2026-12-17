// A second translation unit that includes the header. The test program links it with
// test_mongol_registriin_dugaar.cpp, which proves that every function in the header is inline: a function that
// is not would be defined twice and fail to link.

#include <publicprojects/mongol_registriin_dugaar.hpp>

#include <string_view>

bool second_unit_is_valid(std::string_view value);

bool second_unit_is_valid(std::string_view value) {
    return publicprojects::mongol_registriin_dugaar::is_valid(value);
}
