# ==== portugal-numero-de-identificacao-fiscal
def validate_compact(s)
  # Only digits (else Characters), exactly nine (else Length).
  shape = check_digits(s, 9)
  return shape if shape

  # Digit values: d[0..8] the number, d[8] the check digit.
  d = digits_of(s)
  # Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
  # remainder modulo 11, so 1 to 11.
  check = 11 - (weighted_sum(d, [9, 8, 7, 6, 5, 4, 3, 2]) % 11)
  # 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
  # must match; otherwise Checksum.
  (check >= 10 ? 0 : check) == d[8] ? nil : :checksum
end
# TESTS
def test_checks_ten_and_eleven_map_to_zero
  assert_kind "123456789", nil
  assert_kind "200000080", nil
  assert_kind "200000020", nil
  assert_kind "123456780", :checksum
end
