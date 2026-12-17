# ==== pakistan-computerized-national-identity-card
def validate_compact(s)
  # Digits only (else Characters), thirteen of them (else Length).
  shape = check_digits(s, 13)
  return shape if shape

  # Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
  # they are a Structure error. There is no check digit to apply.
  s[0] >= "1" && s[0] <= "7" ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "352021234567", :length
  assert_kind "0520212345671", :structure
end
