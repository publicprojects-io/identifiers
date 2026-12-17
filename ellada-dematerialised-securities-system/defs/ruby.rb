# ==== ellada-dematerialised-securities-system
def validate_compact(s)
  # Format only: ten digits. No check digit is applied because none is published.
  check_digits(s, 10)
end
# TESTS
def test_covers_worked_cases
  assert_kind "123456789", :length
end
