# ==== espana-tarjeta-sanitaria-individual
def validate_compact(s)
  # Regional layouts differ, so only the character set is common: digits and upper-case
  # letters, else a Characters error.
  return :characters unless is_upper_alnum(s)

  # Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
  # digit is applied because no common one is published.
  (8..16).cover?(s.length) ? nil : :length
end
# TESTS
def test_covers_worked_cases
  assert_kind "00000000000000000000", :length
end
