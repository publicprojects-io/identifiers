# ==== malta-passport-number
def validate_compact(s)
  # Format only: seven digits. No check digit is applied because none is published.
  check_digits(s, 7)
end
# TESTS
def test_covers_worked_cases
  assert_kind "123456", :length
end
