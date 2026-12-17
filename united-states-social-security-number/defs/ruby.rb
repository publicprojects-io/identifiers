# ==== united-states-social-security-number
def validate_compact(s)
  # An SSN is nine digits.
  shape = check_digits(s, 9)
  return shape if shape

  # Digits 1-3 are the area number.
  area = field(s[0...3])
  # The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
  # (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
  # Structure; there is no checksum, so nothing else can be verified.
  if area.zero? || area == 666 || area >= 900 || s[3...5] == "00" || s[5..] == "0000"
    return :structure
  end

  nil
end
# TESTS
def test_checks_excluded_area_group_and_serial
  assert_kind "123-45-6789", nil
  assert_kind "000-45-6789", :structure
  assert_kind "666-45-6789", :structure
  assert_kind "900-45-6789", :structure
  assert_kind "123-00-6789", :structure
  assert_kind "123-45-0000", :structure
end
