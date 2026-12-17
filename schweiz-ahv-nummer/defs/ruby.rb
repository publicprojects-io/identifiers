# ==== schweiz-ahv-nummer
def validate_compact(s)
  # Only digits (else Characters), exactly thirteen (else Length).
  shape = check_digits(s, 13)
  return shape if shape

  # The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
  # Switzerland; any other prefix is not an AHV number (Structure).
  return :structure unless s.start_with?("756")

  # Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
  d = digits_of(s)
  # EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
  # ... (even index weight 1, odd index weight 3) and added up.
  sum = d[0...12].each_with_index.sum { |n, i| n * (i.even? ? 1 : 3) }
  # The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
  # a mismatch with the thirteenth digit is Checksum.
  (10 - (sum % 10)) % 10 == d[12] ? nil : :checksum
end
# TESTS
def test_checks_country_prefix_and_ean13
  assert_kind "756.9217.0706.00", nil
  assert_kind "755.9217.0769.85", :structure
  assert_kind "756.9217.0769.84", :checksum
end
