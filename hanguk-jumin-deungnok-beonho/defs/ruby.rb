# ==== hanguk-jumin-deungnok-beonho
def validate_compact(s)
  # Digits only (else Characters), thirteen of them (else Length).
  shape = check_digits(s, 13)
  return shape if shape

  # Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
  # 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
  century =
    case s[6]
    when "9", "0" then 1800
    when "1", "2", "5", "6" then 1900
    else 2000
    end
  # Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
  # must exist, else a Date error. The legacy check digit is not applied because numbers
  # issued since October 2020 no longer satisfy it.
  is_calendar_date(century + field(s[0...2]), field(s[2...4]), field(s[4...6])) ? nil : :date
end
# TESTS
def test_uses_the_century_digit
  # Century digit 3 means 2000, a leap year, so 29 February exists.
  assert_kind "000229-3000000", nil
  # Century digit 1 means 1900, not a leap year, so 29 February does not exist.
  assert_kind "000229-1000000", :date
end

def test_covers_worked_cases
  assert_kind "800101123456", :length
end
