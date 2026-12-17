# ==== qazaqstan-zheke-saikestendiru-nomiri
def validate_compact(s)
  # An IIN is twelve digits.
  shape = check_digits(s, 12)
  return shape if shape

  d = digits_of(s)
  # Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else
  # Structure.
  return :structure unless d[6].between?(1, 6)

  # Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
  century = 1800 + ((d[6] - 1) / 2 * 100)
  # Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
  # date, leap years included, can be checked; an impossible date is Date.
  year = century + field(s[0...2])
  return :date unless is_calendar_date(year, field(s[2...4]), field(s[4...6]))

  # First pass: the first eleven digits weighted 1 to 11, modulo 11.
  check = weighted_sum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]) % 11
  # A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
  # (3 to 11, then 1, 2).
  check = weighted_sum(d, [3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2]) % 11 if check == 10
  # If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
  # the check. Either failure is Checksum.
  check != 10 && check == d[11] ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "050101300016", :checksum
end
