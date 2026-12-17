# ==== uganda-national-identification-number
def validate_compact(s)
  # Only digits and upper-case letters may appear.
  return :characters unless is_upper_alnum(s)
  # A NIN is exactly fourteen characters.
  return :length if s.length != 14

  # Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
  # is Structure.
  is_upper(s[0...2]) && is_digits(s[2...10]) ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "CM90123456ABC", :length
  assert_kind "C190123456ABCD", :structure
  assert_kind "CM9012345AABCD", :structure
  assert_kind "CF85012345678X", nil
end
