# ==== bharat-permanent-account-number
def validate_compact(s)
  # Only digits and upper-case letters may appear.
  return :characters unless is_upper_alnum(s)
  # A PAN is exactly ten characters.
  return :length if s.length != 10
  # Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
  return :structure unless is_upper(s[0...5]) && is_digits(s[5...9]) && is_upper(s[9..])

  # Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
  # Either failure is Structure. The check letter is not checked.
  "ABCFGHJLPT".include?(s[3]) && field(s[5...9]) != 0 ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "ABCPE1234", :length
  assert_kind "ABCPE12345", :structure
  assert_kind "ABCXE1234F", :structure
  assert_kind "ABCPE0000F", :structure
  assert_kind "ABCCE1234F", nil
end
