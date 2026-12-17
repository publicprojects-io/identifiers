# ==== south-africa-identity-number
def validate_compact(s)
  # A South African ID number is thirteen digits.
  shape = check_digits(s, 13)
  return shape if shape
  # Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
  # is not encoded, so 29 February is allowed in any year; an impossible day is Date.
  return :date unless is_month_day(field(s[2...4]), field(s[4...6]))
  # Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
  # Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
  return :structure unless %w[0 1].include?(s[10])

  # Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
  # check over the whole number; failure is Checksum.
  luhn_valid(s) ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "8001015009287", :structure
end
