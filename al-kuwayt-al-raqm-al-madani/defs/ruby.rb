# ==== al-kuwayt-al-raqm-al-madani
def validate_compact(s)
  # A Civil ID number is twelve digits.
  shape = check_digits(s, 12)
  return shape if shape

  d = digits_of(s)
  # The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
  # is a Structure error.
  return :structure unless (2..3).cover?(d[0])

  # Map 2 to 1900 and 3 to 2000.
  century = 1700 + (d[0] * 100)
  # Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
  return :date unless is_calendar_date(century + field(s[1...3]), field(s[3...5]), field(s[5...7]))

  # The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
  check = 11 - (weighted_sum(d, [2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]) % 11)
  # A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
  # digit must equal it. Either failure is Checksum.
  check < 10 && check == d[11] ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "29001150123", :length
  assert_kind "190011501239", :structure
  assert_kind "290013501239", :date
  assert_kind "290011501238", :checksum
  assert_kind "290011501247", nil
  assert_kind "000000000027", :structure
end
