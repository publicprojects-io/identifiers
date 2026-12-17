# ==== malaysia-kad-pengenalan
def validate_compact(s)
  # A MyKad number is twelve digits.
  shape = check_digits(s, 12)
  return shape if shape

  # Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
  # February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
  # digit odd for men) are not checked. An impossible date is Date.
  is_month_day(field(s[2...4]), field(s[4...6])) ? nil : :date
end
# TESTS
def test_checks_month_day_and_leap_day
  assert_kind "800101-14-5678", nil
  assert_kind "990229-14-5678", nil
  assert_kind "800230-14-5678", :date
end
