# ==== colombia-cedula-de-ciudadania
def validate_compact(s)
  # Format only: 6 to 10 digits once the dots are removed. There is no check digit.
  check_digits(s, 6, 7, 8, 9, 10)
end
# TESTS
def test_covers_worked_cases
  assert_kind "10203040500", :length
end
