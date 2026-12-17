# ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
def validate_compact(s)
  # Digits only (else Characters), fourteen of them (else Length).
  shape = check_digits(s, 14)
  return shape if shape

  # Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
  # other values are a Structure error. No check digit is applied because none is published.
  s[0] >= "1" && s[0] <= "6" ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "3123456789012", :length
  assert_kind "01234567890123", :structure
end
