# ==== pilipinas-philsys-card-number
def validate_compact(s)
  # Format only: sixteen digits. No check digit is applied because none is published.
  check_digits(s, 16)
end
# TESTS
def test_covers_worked_cases
  assert_kind "123456789012", :length
end
