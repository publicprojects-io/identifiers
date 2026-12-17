# ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
def validate_compact(s)
  # A VOEN is ten digits.
  shape = check_digits(s, 10)
  return shape if shape

  # The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
  # The ninth digit is not checked because its algorithm is not published.
  %w[1 2].include?(s[9]) ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "140005742", :length
  assert_kind "1400057423", :structure
  assert_kind "1525855852", nil
end
