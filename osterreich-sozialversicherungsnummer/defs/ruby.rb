# ==== osterreich-sozialversicherungsnummer
def validate_compact(s)
  # Only digits (else Characters), exactly ten (else Length).
  shape = check_digits(s, 10)
  return shape if shape

  # Digit values: d[0..3] serial, d[3] check digit, d[4..10] DDMMYY.
  d = digits_of(s)
  # Serial numbers never start with 0 (Structure).
  return :structure if d[0].zero?
  # Positions 7-8 are the month and 5-6 the day; the year in 9-10 has no century, so the
  # pair only needs to exist in some year, 29 February included (else Date).
  return :date unless is_month_day(field(s[6...8]), field(s[4...6]))

  # Weights 3 7 9 for the serial, 0 for the check digit itself (position 4), and
  # 5 8 4 2 1 6 for the date; the remainder modulo 11 is the check digit.
  remainder = weighted_sum(d, [3, 7, 9, 0, 5, 8, 4, 2, 1, 6]) % 11
  # A remainder of 10 cannot be one digit, so such serials are skipped when issuing;
  # otherwise the fourth digit must match. Both failures are Checksum.
  remainder != 10 && remainder == d[3] ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "0237010180", :structure
end
