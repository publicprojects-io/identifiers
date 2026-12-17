# ==== turkiye-tc-kimlik-numarasi
def validate_compact(s)
  # Only digits (else Characters), exactly eleven (else Length).
  shape = check_digits(s, 11)
  return shape if shape
  # Numbers are never issued with a leading zero (Structure).
  return :structure if s.start_with?("0")

  # Digit values (Ruby integers are signed, and the first check subtracts and can go
  # negative).
  d = digits_of(s)
  # Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
  odd = d[0] + d[2] + d[4] + d[6] + d[8]
  # Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
  even = d[1] + d[3] + d[5] + d[7]
  # First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
  # Ruby % with a positive divisor keeps the result in 0..9 even when the difference is
  # negative.
  return :checksum if ((odd * 7) - even) % 10 != d[9]

  # Second check digit (position 11): the last digit of the sum of the first ten digits.
  d[0...10].sum % 10 == d[10] ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "00000000146", :structure
  assert_kind "20000000146", :checksum
end
