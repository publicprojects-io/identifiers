# ==== magyarorszag-taj-szam
def validate_compact(s)
  # Only digits (else Characters), exactly nine (else Length).
  shape = check_digits(s, 9)
  return shape if shape

  # Digit values: d[0..8] the serial, d[8] the check digit.
  d = digits_of(s)
  # Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
  # must equal the ninth digit, otherwise Checksum.
  weighted_sum(d, [3, 7, 3, 7, 3, 7, 3, 7]) % 10 == d[8] ? nil : :checksum
end
# TESTS
def test_checks_alternating_three_seven_weights
  assert_kind "111 111 110", nil
  assert_kind "123 456 788", nil
  assert_kind "111 111 111", :checksum
end
