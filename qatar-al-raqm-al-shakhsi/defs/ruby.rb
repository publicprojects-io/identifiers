# ==== qatar-al-raqm-al-shakhsi
def validate_compact(s)
  # A QID is eleven digits.
  shape = check_digits(s, 11)
  return shape if shape

  # The first digit is the century of birth: 2 or 3; anything else is Structure.
  %w[2 3].include?(s[0]) ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "2856341234", :length
  assert_kind "18563412345", :structure
end
