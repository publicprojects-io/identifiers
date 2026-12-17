# ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
def validate_compact(s)
  # A personal identification number (PIN) is fourteen digits.
  shape = check_digits(s, 14)
  return shape if shape
  # The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
  # Structure.
  return :structure unless %w[1 2].include?(s[0])

  # Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
  # digit is not checked because its algorithm is not published.
  is_calendar_date(field(s[5...9]), field(s[3...5]), field(s[1...3])) ? nil : :date
end
# TESTS
def test_covers_worked_cases
  assert_kind "2150119901001", :length
  assert_kind "01501199010012", :structure
  assert_kind "23002199010012", :date
  assert_kind "12902200050011", nil
end
