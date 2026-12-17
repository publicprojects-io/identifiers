# ==== peru-documento-nacional-de-identidad
def validate_compact(s)
  # Only digits and upper-case letters may appear (the check character can be a letter).
  return :characters unless is_upper_alnum(s)
  # Eight digits alone, or eight digits plus the check character.
  return :length if s.length != 8 && s.length != 9
  # The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
  # Characters because the number part allows only digits.
  return :characters unless is_digits(s[0...8])
  # Without the optional check character there is nothing more to verify.
  return nil if s.length == 8

  # r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
  # the two equivalent check tables below.
  r = weighted_sum(digits_of(s[0...8]), [3, 2, 7, 6, 5, 4, 3, 2]) % 11
  check = s[8]
  # The check may be printed as a digit (table 65432110987) or as a letter (table
  # KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
  "65432110987"[r] == check || "KJIHGFEDCBA"[r] == check ? nil : :checksum
end
# TESTS
def test_accepts_with_or_without_the_check_character
  # The bare eight-digit number has no check to fail.
  assert_kind "10117410", nil
  # The letter form of the check character is accepted (G pairs with digit 2).
  assert_kind "10117410-G", nil
  # A wrong check digit is rejected.
  assert_kind "10117410-3", :checksum
end

def test_covers_worked_cases
  assert_kind "1011741020", :length
end
