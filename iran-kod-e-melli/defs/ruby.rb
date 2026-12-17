# ==== iran-kod-e-melli
def validate_compact(s)
  # A national code is ten digits (the first three identify the issuing office).
  shape = check_digits(s, 10)
  return shape if shape
  # Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
  # common placeholder input, so ten identical digits are rejected as Structure.
  return :structure if s.each_char.all? { |c| c == s[0] }

  d = digits_of(s)
  # The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
  remainder = weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11
  # A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
  check = remainder < 2 ? remainder : 11 - remainder
  # The tenth digit must equal the computed check, else Checksum.
  check == d[9] ? nil : :checksum
end
# TESTS
def test_checks_repeated_digits_and_low_remainders
  assert_kind "0499370899", nil
  assert_kind "0499370090", nil
  assert_kind "0499370041", nil
  assert_kind "1111111111", :structure
  assert_kind "0499370890", :checksum
end
