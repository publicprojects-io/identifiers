# ==== bharat-ayushman-bharat-health-account-number
def validate_compact(s)
  # Format only: fourteen digits. No check digit is applied because none is published.
  check_digits(s, 14)
end
# TESTS
def test_covers_worked_cases
  assert_kind "1234567890123", :length
end
