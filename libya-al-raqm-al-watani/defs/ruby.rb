# ==== libya-al-raqm-al-watani
def validate_compact(s)
  # A national number is twelve digits.
  shape = check_digits(s, 12)
  return shape if shape
  # The first digit is the sex: 1 male, 2 female; anything else is Structure.
  return :structure unless %w[1 2].include?(s[0])

  # Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
  # check digit is not checked because its algorithm is not published.
  (1900..2099).cover?(field(s[1...5])) ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "11980001234", :length
  assert_kind "319800012345", :structure
  assert_kind "118800012345", :structure
  assert_kind "220050012345", nil
end
