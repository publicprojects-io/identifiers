# ==== latvija-personas-kods
def validate_compact(s)
  # Only digits (else Characters), exactly eleven (else Length).
  shape = check_digits(s, 11)
  return shape if shape
  # New-style codes start with 32 and are otherwise random: no date and no check digit,
  # so nothing more can be verified.
  return nil if s.start_with?("32")

  # Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
  d = digits_of(s)
  # Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
  return :structure if d[6] > 2

  # 0 is the 1800s, 1 the 1900s, 2 the 2000s.
  century = 1800 + (d[6] * 100)
  # Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
  return :date unless is_calendar_date(century + field(s[4...6]), field(s[2...4]),
                                       field(s[0...2]))

  # Weighted sum of the first ten digits (date, century digit and serial) with the fixed
  # weights 1 6 3 7 9 10 5 8 4 2; it is subtracted next.
  sum = weighted_sum(d, [1, 6, 3, 7, 9, 10, 5, 8, 4, 2])
  # The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
  # The sum is at most 9 * 55 = 495, so 1101 - sum is positive; Ruby % is safe anyway.
  check = (1101 - sum) % 11 % 10
  # The eleventh digit must match; otherwise Checksum.
  check == d[10] ? nil : :checksum
end
# TESTS
def test_checks_modern_prefix_and_legacy_century
  assert_kind "32009999999", nil
  assert_kind "290200-20017", nil
  assert_kind "290200-00017", :date
  assert_kind "161175-39997", :structure
  assert_kind "161175-19998", :checksum
end
