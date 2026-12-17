# ==== romania-cod-numeric-personal
def validate_compact(s)
  # Only digits (else Characters), exactly thirteen (else Length).
  shape = check_digits(s, 13)
  return shape if shape

  # Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
  # d[12] check digit.
  d = digits_of(s)
  # The first digit is 1-9; 0 is never used (Structure).
  return :structure if d[0].zero?

  # Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
  # Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
  county = field(s[7...9])
  return :structure unless (1..46).cover?(county) || county == 51 || county == 52

  # Positions 4-5 are the month and 6-7 the day of birth.
  month = field(s[3...5])
  day = field(s[5...7])
  # The first digit gives the century for citizens: odd for men, even for women, with
  # 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
  # foreigners) the century is not encoded.
  century =
    case d[0]
    when 1, 2 then 1900
    when 3, 4 then 1800
    when 5, 6 then 2000
    end
  # With a known century the full date (year from positions 2-3) must exist; without one
  # the month and day only need to exist in some year, 29 February included.
  date_ok =
    if century
      is_calendar_date(century + field(s[1...3]), month, day)
    else
      is_month_day(month, day)
    end
  # An impossible date is reported as Date.
  return :date unless date_ok

  # The check uses the fixed key 279146358279 as weights over the first twelve digits,
  # modulo 11.
  remainder = weighted_sum(d, [2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9]) % 11
  # A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
  # which must match position 13 (else Checksum).
  (remainder == 10 ? 1 : remainder) == d[12] ? nil : :checksum
end
# TESTS
def test_checks_counties_foreigners_and_remainder_ten
  assert_kind "5000229510010", nil
  assert_kind "7990229010012", nil
  assert_kind "1800101010041", nil
  assert_kind "0800101221144", :structure
  assert_kind "1800101471144", :structure
  assert_kind "3000229010010", :date
  assert_kind "1800101221145", :checksum
end
