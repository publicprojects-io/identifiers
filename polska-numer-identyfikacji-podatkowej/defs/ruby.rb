# ==== polska-numer-identyfikacji-podatkowej
def validate_compact(s)
  # Only digits (else Characters), exactly ten (else Length).
  shape = check_digits(s, 10)
  return shape if shape

  # Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
  d = digits_of(s)
  # The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
  remainder = weighted_sum(d, [6, 5, 7, 2, 3, 4, 5, 6, 7]) % 11
  # The remainder is the check digit; 10 cannot be one digit, so such numbers are never
  # issued. A mismatch or a 10 is Checksum.
  remainder != 10 && remainder == d[9] ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "0234563218", :checksum
end
