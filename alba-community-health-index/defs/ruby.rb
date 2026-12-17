# ==== alba-community-health-index
def validate_compact(s)
  # Only digits (else Characters), exactly ten of them (else Length).
  shape = check_digits(s, 10)
  return shape if shape

  # Positions 1-2 are the day and 3-4 the month of birth. The two-digit year in 5-6 has no
  # century, so only a month/day pair that exists in some year (29 February included) is
  # required; anything else is reported as Date.
  return :date unless is_month_day(field(s[2...4]), field(s[0...2]))

  # Digit values: d[0..6] date, d[6..8] serial, d[8] sex (odd male, even female), d[9] check.
  d = digits_of(s)
  # Same Modulus-11 scheme as the NHS number: weights 10 down to 2 over the first nine.
  remainder = weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11
  # 11 minus the remainder, with 11 written as 0.
  check = remainder.zero? ? 0 : 11 - remainder
  # A check of 10 is never issued; otherwise the tenth digit must match. Both are Checksum.
  return :checksum if check == 10 || check != d[9]

  # Date and check digit are both valid.
  nil
end
# TESTS
def test_rejects_wrong_check_and_bad_date
  # The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
  assert_kind "0101801239", :checksum
  # Day 32 does not exist in any month, so the date rule fires before the checksum.
  assert_kind "3201801238", :date
  # Nine digits is one short of the required ten.
  assert_kind "010101001", :length
end
