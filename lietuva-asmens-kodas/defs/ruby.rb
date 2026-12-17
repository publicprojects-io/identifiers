# ==== lietuva-asmens-kodas
def validate_compact(s)
  # Only digits (else Characters), exactly eleven (else Length).
  shape = check_digits(s, 11)
  return shape if shape

  # Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
  d = digits_of(s)
  # The first digit is 1-6 (odd men, even women); 0, 7, 8 and 9 are not used (Structure).
  return :structure unless (1..6).cover?(d[0])

  # 1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s: (d - 1) / 2 is 0, 1 or 2.
  century = 1800 + ((d[0] - 1) / 2 * 100)
  # Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
  return :date unless is_calendar_date(century + field(s[1...3]), field(s[3...5]),
                                       field(s[5...7]))

  # First pass: weights 1 to 9 then 1 over the first ten digits, modulo 11.
  check = weighted_sum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 1]) % 11
  # A remainder of 10 is not a single digit, so a second pass uses weights shifted by two.
  if check == 10
    check = weighted_sum(d, [3, 4, 5, 6, 7, 8, 9, 1, 2, 3]) % 11
    # If that is 10 as well, the check digit is 0.
    check = 0 if check == 10
  end
  # The eleventh digit must match; otherwise Checksum.
  check == d[10] ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "03309240064", :structure
  assert_kind "33319240064", :date
  assert_kind "13309240064", :checksum
end
