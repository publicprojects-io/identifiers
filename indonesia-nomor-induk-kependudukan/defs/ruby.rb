# ==== indonesia-nomor-induk-kependudukan
def validate_compact(s)
  # A NIK is sixteen digits.
  shape = check_digits(s, 16)
  return shape if shape
  # Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
  # No province is numbered 00, so that start is Structure.
  return :structure if s.start_with?("00")

  # Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
  day = field(s[6...8])
  day -= 40 if day > 40
  # Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
  # must be possible in some year, else Date.
  is_month_day(field(s[8...10]), day) ? nil : :date
end
# TESTS
def test_covers_worked_cases
  assert_kind "0071014501800001", :structure
end
