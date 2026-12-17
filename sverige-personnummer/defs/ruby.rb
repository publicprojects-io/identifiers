# ==== sverige-personnummer
def validate_compact(s)
  # Only digits (else Characters), ten or twelve of them (else Length).
  shape = check_digits(s, 10, 12)
  return shape if shape

  # The twelve-digit form only adds the two century digits in front, so dropping them gives
  # the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
  ten = s.length == 12 ? s[2..] : s
  # In the ten-digit form, positions 3-4 are the month and 5-6 the day.
  mm = field(ten[2...4])
  dd = field(ten[4...6])
  # A samordningsnummer (coordination number, for people not registered as residents)
  # adds 60 to the day of birth; subtract it to recover the real day.
  dd -= 60 if dd > 60
  # With a four-digit year the full calendar date can be checked, leap years included.
  # With only YY the century is unknown, so just the month and day ranges are checked.
  date_ok =
    if s.length == 12
      is_calendar_date(field(s[0...4]), mm, dd)
    else
      (1..12).cover?(mm) && (1..31).cover?(dd)
    end
  # An impossible date is reported as Date.
  return :date unless date_ok

  # The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
  # ten digits; the century digits of the long form are not part of it.
  luhn_valid(ten) ? nil : :checksum
end

def compact_unchecked(value)
  # Remove the usual separators, and also "+", which in the printed form replaces "-" for
  # people aged 100 or more and so carries no information the digits need.
  strip_separators(value).delete("+")
end
# TESTS
def test_checks_plus_coordination_and_leap_years
  assert_kind "811218+9876", nil
  assert_kind "811278-9873", nil
  assert_kind "20000229-2399", nil
  assert_kind "19000229-2399", :date
  assert_kind "19811218-9877", :checksum
end
