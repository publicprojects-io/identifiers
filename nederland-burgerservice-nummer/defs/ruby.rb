# ==== nederland-burgerservice-nummer
def validate_compact(s)
  # Only digits (else Characters), exactly nine (else Length).
  shape = check_digits(s, 9)
  return shape if shape

  # Digit values (signed in Ruby, as the last digit has a negative weight).
  d = digits_of(s)
  # The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
  # ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
  sum = d.zip([9, 8, 7, 6, 5, 4, 3, 2, -1]).sum { |a, w| a * w }
  # The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
  # issued. Either failure is Checksum.
  (sum % 11).zero? && sum != 0 ? nil : :checksum
end
# TESTS
def test_checks_elfproef_and_rejects_all_zeros
  assert_kind "111222333", nil
  assert_kind "000000000", :checksum
  assert_kind "111222334", :checksum
end
