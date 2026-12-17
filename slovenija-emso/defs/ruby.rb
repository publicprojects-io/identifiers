# ==== slovenija-emso
def validate_compact(s)
  # Only digits (else Characters), exactly thirteen (else Length).
  shape = check_digits(s, 13)
  return shape if shape

  # Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
  d = digits_of(s)
  # Positions 5-7 are the last three digits of the year of birth.
  yyy = field(s[4...7])
  # Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
  # is 1976).
  year = yyy < 100 ? 2000 + yyy : 1000 + yyy
  # Positions 3-4 month and 1-2 day; the full date must exist (else Date).
  return :date unless is_calendar_date(year, field(s[2...4]), field(s[0...2]))

  # Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
  # minus the remainder modulo 11, with 11 written as 0.
  check = 11 - (weighted_sum(d, [7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11)
  check = 0 if check == 11
  # A check of 10 cannot be written as one digit, so it is never issued; otherwise the
  # thirteenth digit must match. Both failures are Checksum.
  check != 10 && check == d[12] ? nil : :checksum
end
# TESTS
def test_checks_millennium_year_and_unissued_ten
  assert_kind "2902000500004", nil
  assert_kind "0101006500030", nil
  assert_kind "0101006500090", :checksum
  assert_kind "2902900500004", :date
end
