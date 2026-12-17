# ==== lietuva-pasas
def validate_compact(s)
  # Format only: eight digits. No check digit is applied because none is published.
  check_digits(s, 8)
end
# TESTS
def test_covers_worked_cases
  assert_kind "1234567", :length
end
