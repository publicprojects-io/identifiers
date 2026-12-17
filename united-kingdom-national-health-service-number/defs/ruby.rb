# ==== united-kingdom-national-health-service-number
def validate_compact(s)
  # Only digits are allowed (else Characters), and exactly ten of them (else Length).
  shape = check_digits(s, 10)
  return shape if shape

  # Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
  d = digits_of(s)
  # Multiply digits 1 to 9 by 10, 9, ..., 2 (the leftmost digit carries the highest weight)
  # and keep the remainder modulo 11; the tenth digit is not weighted.
  remainder = weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11
  # The check digit is 11 minus the remainder, except that 11 (remainder 0) is written as 0.
  check = remainder.zero? ? 0 : 11 - remainder
  # A check of 10 cannot be written as one digit, so such numbers are never issued; any
  # other mismatch with the tenth digit is a typing error. Both report Checksum.
  return :checksum if check == 10 || check != d[9]

  # All rules passed.
  nil
end
# TESTS
def test_checks_modulus11_and_unissued_ten
  assert_kind "9434765080", nil
  assert_kind "9434765030", :checksum
  assert_kind "9434765918", :checksum
end
