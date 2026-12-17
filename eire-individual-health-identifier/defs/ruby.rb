# ==== eire-individual-health-identifier
def validate_compact(s)
  # Format only: ten digits. No check digit is applied because the HSE publishes none.
  check_digits(s, 10)
end
# TESTS
def test_covers_worked_cases
  assert_kind "123456789", :length
end
