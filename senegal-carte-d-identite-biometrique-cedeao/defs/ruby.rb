# ==== senegal-carte-d-identite-biometrique-cedeao
def validate_compact(s)
  # A card number is seventeen digits.
  shape = check_digits(s, 17)
  return shape if shape
  # The first digit is the sex: 1 male, 2 female; anything else is Structure.
  return :structure unless %w[1 2].include?(s[0])

  # Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
  is_calendar_date(field(s[3...7]), field(s[7...9]), field(s[9...11])) ? nil : :date
end
# TESTS
def test_covers_worked_cases
  assert_kind "1011980011512345", :length
  assert_kind "30119800115123456", :structure
  assert_kind "10119800230123456", :date
  assert_kind "21420000229000011", nil
end
