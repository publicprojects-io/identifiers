# ==== nhs-number
def validate_compact(s)
  # Only digits are allowed (else Characters), and exactly ten of them (else Length).
  shape = check_digits(s, 10)
  return shape if shape

  # Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
  d = digits_of(s)
  # Multiply digits 1 to 9 by 10, 9, ..., 2 (the leftmost digit carries the highest weight)
  # and keep the remainder modulo 11; the tenth digit is not weighted.
  remainder = weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11
  # The check digit is 11 minus the remainder, except that 11 (remainder 0) is written as 0.
  check = remainder.zero? ? 0 : 11 - remainder
  # A check of 10 cannot be written as one digit, so such numbers are never issued; any
  # other mismatch with the tenth digit is a typing error. Both report Checksum.
  return :checksum if check == 10 || check != d[9]

  # All rules passed.
  nil
end
# TESTS
def test_checks_modulus11_and_unissued_ten
  assert_kind "9434765080", nil
  assert_kind "9434765030", :checksum
  assert_kind "9434765918", :checksum
end

# ==== alba-community-health-index
def validate_compact(s)
  # Only digits (else Characters), exactly ten of them (else Length).
  shape = check_digits(s, 10)
  return shape if shape

  # Positions 1-2 are the day and 3-4 the month of birth. The two-digit year in 5-6 has no
  # century, so only a month/day pair that exists in some year (29 February included) is
  # required; anything else is reported as Date.
  return :date unless is_month_day(field(s[2...4]), field(s[0...2]))

  # Digit values: d[0..6] date, d[6..8] serial, d[8] sex (odd male, even female), d[9] check.
  d = digits_of(s)
  # Same Modulus-11 scheme as the NHS number: weights 10 down to 2 over the first nine.
  remainder = weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11
  # 11 minus the remainder, with 11 written as 0.
  check = remainder.zero? ? 0 : 11 - remainder
  # A check of 10 is never issued; otherwise the tenth digit must match. Both are Checksum.
  return :checksum if check == 10 || check != d[9]

  # Date and check digit are both valid.
  nil
end
# TESTS
def test_rejects_wrong_check_and_bad_date
  # The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
  assert_kind "0101801239", :checksum
  # Day 32 does not exist in any month, so the date rule fires before the checksum.
  assert_kind "3201801238", :date
  # Nine digits is one short of the required ten.
  assert_kind "010101001", :length
end

# ==== belgique-numero-de-registre-national
def validate_compact(s)
  # Only digits (else Characters), exactly eleven (else Length).
  shape = check_digits(s, 11)
  return shape if shape

  # Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
  month = field(s[2...4])
  day = field(s[4...6])
  # Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
  # people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
  # month, giving 20-32 or 40-52. Any other month value is a Date error.
  return :date if month > 12 && !(20..32).cover?(month) && !(40..52).cover?(month)
  # The day may be 00 (unknown) but never above 31. The month/day pair is not checked
  # against a calendar because of these placeholder values.
  return :date if day > 31
  # Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
  # which is a Structure error rather than a date or checksum problem.
  return :structure if field(s[6...9]).zero?

  # Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
  check = number(s[9..])
  base = number(s[0...9])
  # The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
  expected = ->(n) { 97 - (n % 97) }
  # For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
  # is the same as adding 2,000,000,000. The century is not written anywhere else, so the
  # number is valid if either form matches; neither matching is a Checksum error.
  if check == expected.call(base) || check == expected.call(2_000_000_000 + base)
    nil
  else
    :checksum
  end
end
# TESTS
def test_covers_worked_cases
  assert_kind "20.01.01-001.37", nil
end

def test_checks_century_bis_months_and_serial
  assert_kind "00.01.01-001.05", nil
  assert_kind "85.27.30-033.71", nil
  assert_kind "85.47.30-033.17", nil
  assert_kind "85.00.00-001.38", nil
  assert_kind "85.13.01-001.00", :date
  assert_kind "85.07.30-000.61", :structure
  assert_kind "85.07.30-033.29", :checksum
end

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

# ==== polska-pesel
def validate_compact(s)
  # Only digits (else Characters), exactly eleven (else Length).
  shape = check_digits(s, 11)
  return shape if shape

  # Digit values: d[0..6] date, d[6..10] serial (d[9] even for women), d[10] check digit.
  d = digits_of(s)
  # Positions 1-2 are the year within the century.
  yy = field(s[0...2])
  # Positions 3-4 are the month plus a century offset (01-12, 21-32, 41-52, 61-72, 81-92).
  month_field = field(s[2...4])
  # Positions 5-6 are the day.
  dd = field(s[4...6])
  # Each block of twenty month values belongs to one century: +0 for the 1900s, +20 for the
  # 2000s, +40 for the 2100s, +60 for the 2200s, +80 for the 1800s. 100 and above cannot
  # encode any century, so it is a Date error.
  century =
    case month_field / 20
    when 0 then 1900
    when 1 then 2000
    when 2 then 2100
    when 3 then 2200
    when 4 then 1800
    else return :date
    end
  # With the century known, the real month is the remainder and the full date must exist
  # (leap years included); otherwise Date.
  return :date unless is_calendar_date(century + yy, month_field % 20, dd)

  # Weights 1 3 7 9 repeat over the first ten digits. The check digit is what brings the
  # weighted sum up to a multiple of 10: 10 minus the last digit of the sum, with 10 -> 0.
  check = (10 - (weighted_sum(d, [1, 3, 7, 9, 1, 3, 7, 9, 1, 3]) % 10)) % 10
  # The eleventh digit must equal it; otherwise Checksum.
  check == d[10] ? nil : :checksum
end
# TESTS
def test_checks_century_offsets_and_leap_years
  assert_kind "99810100006", nil
  assert_kind "00222900009", nil
  assert_kind "00610100006", nil
  assert_kind "00422900009", :date
  assert_kind "44051401358", :checksum
end

# ==== schweiz-ahv-nummer
def validate_compact(s)
  # Only digits (else Characters), exactly thirteen (else Length).
  shape = check_digits(s, 13)
  return shape if shape

  # The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
  # Switzerland; any other prefix is not an AHV number (Structure).
  return :structure unless s.start_with?("756")

  # Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
  d = digits_of(s)
  # EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
  # ... (even index weight 1, odd index weight 3) and added up.
  sum = d[0...12].each_with_index.sum { |n, i| n * (i.even? ? 1 : 3) }
  # The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
  # a mismatch with the thirteenth digit is Checksum.
  (10 - (sum % 10)) % 10 == d[12] ? nil : :checksum
end
# TESTS
def test_checks_country_prefix_and_ean13
  assert_kind "756.9217.0706.00", nil
  assert_kind "755.9217.0769.85", :structure
  assert_kind "756.9217.0769.84", :checksum
end

# ==== france-numero-d-identification-au-repertoire
def validate_compact(s)
  # The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
  # including lower case, or an empty string, is a Characters error.
  return :characters unless s.match?(/\A[0-9AB]+\z/)
  # Thirteen-character body plus a two-digit key.
  return :length if s.length != 15

  # Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
  # 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
  # may hold a letter.
  department = s[5...7]
  # Everything before and after the department must be digits, and the department itself
  # either two digits or 2A / 2B; a letter anywhere else is a Structure error.
  if !is_digits(s[0...5]) ||
     !(is_digits(department) || department == "2A" || department == "2B") ||
     !is_digits(s[7..])
    return :structure
  end

  # For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
  # whole island was department 20), turning the body into a plain 13-digit number.
  body = s[0...13].gsub("2A", "19").gsub("2B", "18")
  # The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
  # taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
  97 - modulo(body, 97) == number(s[13..]) ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "A55081416802538", :structure
  assert_kind "055081416802538", :checksum
end

# ==== turkiye-tc-kimlik-numarasi
def validate_compact(s)
  # Only digits (else Characters), exactly eleven (else Length).
  shape = check_digits(s, 11)
  return shape if shape
  # Numbers are never issued with a leading zero (Structure).
  return :structure if s.start_with?("0")

  # Digit values (Ruby integers are signed, and the first check subtracts and can go
  # negative).
  d = digits_of(s)
  # Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
  odd = d[0] + d[2] + d[4] + d[6] + d[8]
  # Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
  even = d[1] + d[3] + d[5] + d[7]
  # First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
  # Ruby % with a positive divisor keeps the result in 0..9 even when the difference is
  # negative.
  return :checksum if ((odd * 7) - even) % 10 != d[9]

  # Second check digit (position 11): the last digit of the sum of the first ten digits.
  d[0...10].sum % 10 == d[10] ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "00000000146", :structure
  assert_kind "20000000146", :checksum
end

# ==== bulgaria-edinen-grazhdanski-nomer
def validate_compact(s)
  # Only digits (else Characters), exactly ten (else Length).
  shape = check_digits(s, 10)
  return shape if shape

  # Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
  d = digits_of(s)
  # Positions 1-2 are the year within the century.
  yy = field(s[0...2])
  # Positions 3-4 are the month plus a century offset.
  month_field = field(s[2...4])
  # 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
  # offset gives the real month; out-of-range values are caught by the date check below.
  century, month =
    if month_field > 40
      [2000, month_field - 40]
    elsif month_field > 20
      [1800, month_field - 20]
    else
      [1900, month_field]
    end
  # Positions 5-6 are the day; the full date must exist in that year (else Date).
  return :date unless is_calendar_date(century + yy, month, field(s[4...6]))

  # Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
  # modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
  # written as 0 (the extra modulo 10 does exactly that).
  check = weighted_sum(d, [2, 4, 8, 5, 10, 9, 7, 3, 6]) % 11 % 10
  # The tenth digit must match; otherwise Checksum.
  check == d[9] ? nil : :checksum
end
# TESTS
def test_checks_century_months_and_remainder_ten
  assert_kind "9921010012", nil
  assert_kind "0042290016", nil
  assert_kind "7501010010", nil
  assert_kind "0022290016", :date
  assert_kind "7523169264", :checksum
end

# ==== norge-fodselsnummer
def validate_compact(s)
  # Only digits (else Characters), exactly eleven (else Length).
  shape = check_digits(s, 11)
  return shape if shape

  # Digit values: d[0..6] date, d[6..9] individual number, d[9] and d[10] check digits.
  d = digits_of(s)
  # Positions 1-2 are the day and 3-4 the month of birth.
  day = field(s[0...2])
  month = field(s[2...4])
  # A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
  # to the day; remove it to get the real day.
  day -= 40 if day > 40
  # An H-number (a temporary health-care number) adds 40 to the month in the same way.
  month -= 40 if month > 40
  # Positions 5-6 are the year within the century.
  yy = field(s[4...6])
  # Positions 7-9 are the individual number; its range, together with the year, fixes the
  # century of birth.
  serial = field(s[6...9])
  # Allocation rules:
  #   000-499 -> 1900-1999
  #   500-749 with year 54-99 -> 1854-1899
  #   900-999 with year 40-99 -> 1940-1999
  #   500-999 with year 00-39 -> 2000-2039
  # Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
  # birth year cannot be determined and the number is reported as Date.
  century =
    if serial < 500
      1900
    elsif serial < 750 && yy >= 54
      1800
    elsif serial >= 900 && yy >= 40
      1900
    elsif yy < 40
      2000
    else
      return :date
    end
  # The resulting full date must exist, leap years included (else Date).
  return :date unless is_calendar_date(century + yy, month, day)

  # Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is
  # written as 0. A result of 10 is kept as 10 so it can be rejected below.
  k = lambda do |weights|
    n = 11 - (weighted_sum(d, weights) % 11)
    n == 11 ? 0 : n
  end
  # The first check digit (position 10) covers the nine date and individual digits.
  k1 = k.call([3, 7, 6, 1, 8, 9, 4, 5, 2])
  # The second check digit (position 11) covers those nine plus the first check digit.
  k2 = k.call([5, 4, 3, 2, 7, 6, 5, 4, 3, 2])
  # Both must match their positions, and neither may be 10, because individual numbers
  # that would produce a two-digit check are skipped when numbers are issued (Checksum).
  k1 == d[9] && k2 == d[10] && k1 != 10 && k2 != 10 ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "81010750160", :date
  assert_kind "11010750160", :checksum
end

# ==== eesti-isikukood
def validate_compact(s)
  # Only digits (else Characters), exactly eleven (else Length).
  shape = check_digits(s, 11)
  return shape if shape

  # Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
  d = digits_of(s)
  # The first digit is 1-8: odd for men, even for women, with each pair naming a century
  # (1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s, 7-8 the 2100s). 0 or 9 is Structure.
  return :structure unless (1..8).cover?(d[0])

  # Map each pair of first digits to its century: (d - 1) / 2 is 0, 1, 2 or 3.
  century = 1800 + ((d[0] - 1) / 2 * 100)
  # Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
  return :date unless is_calendar_date(century + field(s[1...3]), field(s[3...5]),
                                       field(s[5...7]))

  # The eleventh digit is the two-pass Modulus-11 check shared with Lithuania.
  baltic_check(d) == d[10] ? nil : :checksum
end

# The Estonian and Lithuanian check digit over the first ten digits of +d+: the weighted sum
# with weights 1 2 3 4 5 6 7 8 9 1 modulo 11; if that remainder is 10 (not a single digit), a
# second pass with weights 3 4 5 6 7 8 9 1 2 3; and if that is 10 as well, the check is 0.
def baltic_check(d)
  # First pass: first-level weights 1 to 9, then 1 again for the tenth digit.
  check = weighted_sum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 1]) % 11
  # A remainder of 10 cannot be written as one digit, so the weights are shifted by two
  # (second-level weights 3 to 9, then 1 to 3) and the remainder taken again.
  if check == 10
    check = weighted_sum(d, [3, 4, 5, 6, 7, 8, 9, 1, 2, 3]) % 11
    # If the second pass also gives 10, the check digit is defined as 0.
    check = 0 if check == 10
  end
  # The resulting single digit, 0 to 9.
  check
end
# TESTS
def test_checks_two_pass_modulus11_and_century
  assert_kind "50002290013", nil
  assert_kind "37605030064", nil
  assert_kind "30001010060", nil
  assert_kind "97605030299", :structure
  assert_kind "10002290013", :date
  assert_kind "37605030290", :checksum
end

# ==== rodne-cislo
def validate_compact(s)
  # Only digits (else Characters); nine (old format) or ten (with check digit), else Length.
  shape = check_digits(s, 9, 10)
  return shape if shape

  # Positions 1-2 are the year, 3-4 the month (with offsets), 5-6 the day.
  yy = field(s[0...2])
  month = field(s[2...4])
  day = field(s[4...6])
  # The nine-digit form was only issued before 1954; a nine-digit number with a year of
  # 54 or above is not a shape that exists (Structure).
  return :structure if s.length == 9 && yy >= 54

  # Women have 50 added to the month; remove it.
  month -= 50 if month > 50
  # Since 2004, 20 more is added when all serial numbers for a birth date are used up;
  # remove that too (a woman's month can thus be 71-82).
  month -= 20 if month > 20
  # Ten-digit numbers started in 1954, so a ten-digit number with a year below 54 is from
  # the 2000s; everything else is from the 1900s.
  year = s.length == 10 && yy < 54 ? 2000 + yy : 1900 + yy
  # The full date must exist in that year (else Date).
  return :date unless is_calendar_date(year, month, day)
  # The old nine-digit numbers have no check digit, so a valid date is all there is.
  return nil if s.length == 9

  # Positions 1-9 and the check digit in position 10.
  first9 = number(s[0...9])
  check = number(s[9..])
  # The check digit makes the whole ten-digit number divisible by 11. When the first nine
  # modulo 11 gave 10, no digit could do that, and until 1985 such numbers were issued with
  # a check of 0 instead. Neither case holding is a Checksum error.
  if (number(s) % 11).zero? || (first9 % 11 == 10 && check.zero?)
    nil
  else
    :checksum
  end
end
# TESTS
def test_checks_nine_digit_overflow_month_and_mod11
  assert_kind "530101/123", nil
  assert_kind "540101/123", :structure
  assert_kind "047101/0012", nil
  assert_kind "800101/0040", nil
  assert_kind "010229/0016", :date
  assert_kind "736028/5164", :checksum
end

# ==== magyarorszag-taj-szam
def validate_compact(s)
  # Only digits (else Characters), exactly nine (else Length).
  shape = check_digits(s, 9)
  return shape if shape

  # Digit values: d[0..8] the serial, d[8] the check digit.
  d = digits_of(s)
  # Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
  # must equal the ninth digit, otherwise Checksum.
  weighted_sum(d, [3, 7, 3, 7, 3, 7, 3, 7]) % 10 == d[8] ? nil : :checksum
end
# TESTS
def test_checks_alternating_three_seven_weights
  assert_kind "111 111 110", nil
  assert_kind "123 456 788", nil
  assert_kind "111 111 111", :checksum
end

# ==== rossiya-snils
def validate_compact(s)
  # Only digits (else Characters), exactly eleven (else Length).
  shape = check_digits(s, 11)
  return shape if shape

  # Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
  sum = weighted_sum(digits_of(s), [9, 8, 7, 6, 5, 4, 3, 2, 1])
  # The two-digit check: the sum itself when it fits in two digits; otherwise the sum
  # modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
  # or 101 both end up as 00 through this rule.
  check =
    if sum < 100
      sum
    elsif sum % 101 == 100
      0
    else
      sum % 101
    end
  # Positions 10-11 read as a two-digit number must match; otherwise Checksum.
  check == number(s[9..]) ? nil : :checksum
end
# TESTS
def test_checks_hundred_and_hundred_one_thresholds
  assert_kind "112-233-445 95", nil
  assert_kind "22222207800", nil
  assert_kind "22222207900", nil
  assert_kind "99999999093", nil
  assert_kind "22222207801", :checksum
end

# ==== suomi-henkilotunnus
def validate_compact(s)
  # Expected shape: eleven characters; positions 1-6 digits (DDMMYY); position 7 a century
  # sign (+, -, A-F, or U-Y, the extra 1900s signs introduced in 2023); positions 8-10
  # digits (individual number); position 11 a digit or upper-case check character. The
  # ASCII test comes first, so after it s.length is the byte length and s[i] a single byte.
  shape = s.ascii_only? &&
          s.length == 11 &&
          is_digits(s[0...6]) &&
          s[6].match?(/\A[-+A-FU-Y]\z/) &&
          is_digits(s[7...10]) &&
          s[10].match?(/\A[0-9A-Z]\z/)
  # A string of the right length (in characters) has a wrong character somewhere, so it is
  # reported as Characters; any other length is Length.
  return s.length == 11 ? :characters : :length unless shape

  # The century sign in position 7: + is the 1800s, A-F the 2000s, - and U-Y the 1900s.
  century =
    if s[6] == "+"
      1800
    elsif s[6] >= "A" && s[6] <= "F"
      2000
    else
      1900
    end
  # Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
  return :date unless is_calendar_date(century + field(s[4...6]), field(s[2...4]),
                                       field(s[0...2]))

  # Positions 8-10 are the individual number: 002-899 for ordinary numbers (odd for men,
  # even for women). 000 and 001 are unused and 900-999 are temporary numbers (Structure).
  serial = field(s[7...10])
  return :structure unless (2..899).cover?(serial)

  # The check is computed on the nine digits DDMMYYZZZ read as one number, with the century
  # sign left out.
  n = number(s[0...6] + s[7...10])
  # The 31 check characters: the digits and the letters A-Y without G, I, O, Q and Z, which
  # are left out because they are easily confused with other characters.
  table = "0123456789ABCDEFHJKLMNPRSTUVWXY"
  # The remainder modulo 31 picks the character (it is always below 31).
  # Position 11 must be that character; otherwise Checksum.
  table[n % 31] == s[10] ? nil : :checksum
end

def compact_unchecked(value)
  # Only spaces are removed: "-" and "+" are century signs and must stay in the value.
  value.delete(" ")
end
# TESTS
def test_covers_prose_example
  assert_kind "311280-888Y", nil
end

def test_checks_century_signs_serial_and_leap_year
  assert_kind "131052+308T", nil
  assert_kind "131052U308T", nil
  assert_kind "290200A002C", nil
  assert_kind "290200+002C", :date
  assert_kind "131052-001B", :structure
  assert_kind "131052-900T", :structure
  assert_kind "131052-308A", :checksum
end

# ==== italia-codice-fiscale
def validate_compact(s)
  # Omocodia: when two people would get the same code, digits are replaced (from the right)
  # by these letters, L standing for 0, M for 1, ... V for 9.
  omocodia = "LMNPQRSTUV"
  # Month letters: A January, B February, C March, D April, E May, H June, L July,
  # M August, P September, R October, S November, T December.
  months = "ABCDEHLMPRST"
  # Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
  # value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
  # letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
  # fixed by the decree that defines the code. Even positions use the plain value.
  odd = [
    1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18,
    20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23
  ]
  # Only digits and upper-case letters may appear (else Characters).
  return :characters unless is_upper_alnum(s)
  # Always sixteen characters (else Length).
  return :length if s.length != 16

  # A "numeric" position holds a digit or, after omocodia, its replacement letter.
  numeric = ->(c) { (c >= "0" && c <= "9") || omocodia.include?(c) }
  upper = ->(c) { c >= "A" && c <= "Z" }
  # Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
  # 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
  # A letter where a number belongs, or vice versa, is a Structure error.
  shape = s[0...6].each_char.all?(upper) &&
          numeric.call(s[6]) &&
          numeric.call(s[7]) &&
          upper.call(s[8]) &&
          numeric.call(s[9]) &&
          numeric.call(s[10]) &&
          upper.call(s[11]) &&
          s[12...15].each_char.all?(numeric) &&
          upper.call(s[15])
  return :structure unless shape

  # Read a numeric position back as its digit, undoing any omocodia replacement.
  digit = ->(c) { omocodia.index(c) || (c.ord - 48) }
  # Position 9 must be one of the twelve month letters; any other letter is Date.
  month = months.index(s[8])
  return :date if month.nil?

  # Positions 10-11 are the day of birth.
  day = (digit.call(s[9]) * 10) + digit.call(s[10])
  # Women have 40 added to the day (41-71); remove it to get the real day.
  day -= 40 if day > 40
  # The year in positions 7-8 has no century, so the month (index + 1) and day only need
  # to exist in some year, 29 February included (else Date).
  return :date unless is_month_day(month + 1, day)

  # Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
  # through the odd table and even positions (index 1, 3, ...) at their plain value. The
  # check is computed on the characters as written, omocodia letters included.
  sum = s[0...15].each_char.each_with_index.sum do |c, i|
    # A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
    value = c >= "0" && c <= "9" ? c.ord - 48 : c.ord - 65
    i.even? ? odd[value] : value
  end
  # The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
  s[15].ord - 65 == sum % 26 ? nil : :checksum
end

def compact_unchecked(value)
  # Only spaces are removed; letters are not re-cased, so lower case is reported later.
  value.delete(" ")
end
# TESTS
def test_covers_worked_cases
  assert_kind "RSSMRA62B25E205I", nil
  assert_kind "RSSMRA62B25E205Y", :checksum
end

def test_checks_female_day_and_omocodia
  assert_kind "RSSMRA85T50A562W", nil
  assert_kind "RSSMRA85T10A56NH", nil
  assert_kind "RSSMRA85G10A562S", :date
  assert_kind "RSSMRA85B70A562S", :date
  assert_kind "RSSMRA85T101562S", :structure
end

# ==== portugal-numero-de-identificacao-fiscal
def validate_compact(s)
  # Only digits (else Characters), exactly nine (else Length).
  shape = check_digits(s, 9)
  return shape if shape

  # Digit values: d[0..8] the number, d[8] the check digit.
  d = digits_of(s)
  # Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
  # remainder modulo 11, so 1 to 11.
  check = 11 - (weighted_sum(d, [9, 8, 7, 6, 5, 4, 3, 2]) % 11)
  # 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
  # must match; otherwise Checksum.
  (check >= 10 ? 0 : check) == d[8] ? nil : :checksum
end
# TESTS
def test_checks_ten_and_eleven_map_to_zero
  assert_kind "123456789", nil
  assert_kind "200000080", nil
  assert_kind "200000020", nil
  assert_kind "123456780", :checksum
end

# ==== latvija-personas-kods
def validate_compact(s)
  # Only digits (else Characters), exactly eleven (else Length).
  shape = check_digits(s, 11)
  return shape if shape
  # New-style codes start with 32 and are otherwise random: no date and no check digit,
  # so nothing more can be verified.
  return nil if s.start_with?("32")

  # Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
  d = digits_of(s)
  # Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
  return :structure if d[6] > 2

  # 0 is the 1800s, 1 the 1900s, 2 the 2000s.
  century = 1800 + (d[6] * 100)
  # Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
  return :date unless is_calendar_date(century + field(s[4...6]), field(s[2...4]),
                                       field(s[0...2]))

  # Weighted sum of the first ten digits (date, century digit and serial) with the fixed
  # weights 1 6 3 7 9 10 5 8 4 2; it is subtracted next.
  sum = weighted_sum(d, [1, 6, 3, 7, 9, 10, 5, 8, 4, 2])
  # The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
  # The sum is at most 9 * 55 = 495, so 1101 - sum is positive; Ruby % is safe anyway.
  check = (1101 - sum) % 11 % 10
  # The eleventh digit must match; otherwise Checksum.
  check == d[10] ? nil : :checksum
end
# TESTS
def test_checks_modern_prefix_and_legacy_century
  assert_kind "32009999999", nil
  assert_kind "290200-20017", nil
  assert_kind "290200-00017", :date
  assert_kind "161175-39997", :structure
  assert_kind "161175-19998", :checksum
end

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

# ==== hrvatska-osobni-identifikacijski-broj
def validate_compact(s)
  # Only digits (else Characters), exactly eleven (else Length).
  shape = check_digits(s, 11)
  return shape if shape

  # Digit values: d[0..10] the random number, d[10] the check digit. The OIB carries no
  # date or other meaning, so the check is the only rule.
  d = digits_of(s)
  # ISO 7064 MOD 11,10 is a hybrid system: start with 10, and for each digit add it modulo
  # 10 (with 0 replaced by 10), then double modulo 11.
  a = 10
  d[0...10].each do |n|
    # Add the digit modulo 10.
    a = (a + n) % 10
    # Use 10 instead of 0, so the doubling below never collapses to 0.
    a = 10 if a.zero?
    # Double modulo 11.
    a = a * 2 % 11
  end
  # The check digit is 11 minus the final value, with 10 written as 0.
  check = 11 - a == 10 ? 0 : 11 - a
  # The eleventh digit must match; otherwise Checksum.
  check == d[10] ? nil : :checksum
end
# TESTS
def test_checks_iso7064_mod_11_10
  assert_kind "69435151530", nil
  assert_kind "10000000000", nil
  assert_kind "69435151531", :checksum
end

# ==== slovenija-emso
def validate_compact(s)
  # Only digits (else Characters), exactly thirteen (else Length).
  shape = check_digits(s, 13)
  return shape if shape

  # Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
  d = digits_of(s)
  # Positions 5-7 are the last three digits of the year of birth.
  yyy = field(s[4...7])
  # Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
  # is 1976).
  year = yyy < 100 ? 2000 + yyy : 1000 + yyy
  # Positions 3-4 month and 1-2 day; the full date must exist (else Date).
  return :date unless is_calendar_date(year, field(s[2...4]), field(s[0...2]))

  # Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
  # minus the remainder modulo 11, with 11 written as 0.
  check = 11 - (weighted_sum(d, [7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11)
  check = 0 if check == 11
  # A check of 10 cannot be written as one digit, so it is never issued; otherwise the
  # thirteenth digit must match. Both failures are Checksum.
  check != 10 && check == d[12] ? nil : :checksum
end
# TESTS
def test_checks_millennium_year_and_unissued_ten
  assert_kind "2902000500004", nil
  assert_kind "0101006500030", nil
  assert_kind "0101006500090", :checksum
  assert_kind "2902900500004", :date
end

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

# ==== osterreich-sozialversicherungsnummer
def validate_compact(s)
  # Only digits (else Characters), exactly ten (else Length).
  shape = check_digits(s, 10)
  return shape if shape

  # Digit values: d[0..3] serial, d[3] check digit, d[4..10] DDMMYY.
  d = digits_of(s)
  # Serial numbers never start with 0 (Structure).
  return :structure if d[0].zero?
  # Positions 7-8 are the month and 5-6 the day; the year in 9-10 has no century, so the
  # pair only needs to exist in some year, 29 February included (else Date).
  return :date unless is_month_day(field(s[6...8]), field(s[4...6]))

  # Weights 3 7 9 for the serial, 0 for the check digit itself (position 4), and
  # 5 8 4 2 1 6 for the date; the remainder modulo 11 is the check digit.
  remainder = weighted_sum(d, [3, 7, 9, 0, 5, 8, 4, 2, 1, 6]) % 11
  # A remainder of 10 cannot be one digit, so such serials are skipped when issuing;
  # otherwise the fourth digit must match. Both failures are Checksum.
  remainder != 10 && remainder == d[3] ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "0237010180", :structure
end

# ==== island-kennitala
def validate_compact(s)
  # Only digits (else Characters), exactly ten (else Length).
  shape = check_digits(s, 10)
  return shape if shape

  # Digit values: d[0..6] DDMMYY, d[6..8] random, d[8] check digit, d[9] century.
  d = digits_of(s)
  # The last digit gives the century: 8 the 1800s, 9 the 1900s, 0 the 2000s. Any other
  # value is not used (Structure).
  century =
    case d[9]
    when 8 then 1800
    when 9 then 1900
    when 0 then 2000
    else return :structure
    end
  # Positions 1-2 are the day of birth, or for an organisation the day of founding plus 40.
  day = field(s[0...2])
  # Remove the organisation offset to get the real day.
  day -= 40 if day > 40
  # Positions 5-6 year and 3-4 month; the full date must exist (else Date).
  return :date unless is_calendar_date(century + field(s[4...6]), field(s[2...4]), day)

  # Weights 3 2 7 6 5 4 3 2 over the first eight digits; the check is 11 minus the
  # remainder modulo 11, with 11 written as 0.
  check = 11 - (weighted_sum(d, [3, 2, 7, 6, 5, 4, 3, 2]) % 11)
  check = 0 if check == 11
  # A check of 10 is never issued; otherwise the ninth digit must match (else Checksum).
  check != 10 && check == d[8] ? nil : :checksum
end
# TESTS
def test_checks_organisation_day_century_and_ten
  assert_kind "5201740019", nil
  assert_kind "2902000080", nil
  assert_kind "1201740709", :checksum
  assert_kind "1201743391", :structure
  assert_kind "2902000088", :date
end

# ==== deutschland-krankenversichertennummer
def validate_compact(s)
  # Only digits and upper-case letters may appear (else Characters).
  return :characters unless is_upper_alnum(s)
  # Always ten characters (else Length).
  return :length if s.length != 10
  # Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
  # A letter elsewhere or a digit in front is Structure.
  return :structure if !(s[0] >= "A" && s[0] <= "Z") || !is_digits(s[1..])

  # The letter's place in the alphabet, 1 (A) to 26 (Z).
  position = s[0].ord - 65 + 1
  # Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
  # ... followed by the eight serial digits, giving the ten digits that are checked.
  digits = [position / 10, position % 10] + digits_of(s[1...9])
  # Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
  # doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
  sum = digits.each_with_index.sum do |n, i|
    product = n * (i.even? ? 1 : 2)
    (product / 10) + (product % 10)
  end
  # The last digit of the sum is the check digit in position 10 (else Checksum).
  sum % 10 == s[9].ord - 48 ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "0123456780", :structure
end

# ==== polska-numer-identyfikacji-podatkowej
def validate_compact(s)
  # Only digits (else Characters), exactly ten (else Length).
  shape = check_digits(s, 10)
  return shape if shape

  # Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
  d = digits_of(s)
  # The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
  remainder = weighted_sum(d, [6, 5, 7, 2, 3, 4, 5, 6, 7]) % 11
  # The remainder is the check digit; 10 cannot be one digit, so such numbers are never
  # issued. A mismatch or a 10 is Checksum.
  remainder != 10 && remainder == d[9] ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "0234563218", :checksum
end

# ==== united-kingdom-national-insurance-number
def validate_compact(s)
  # Only digits and upper-case letters may appear (else Characters).
  return :characters unless is_upper_alnum(s)
  # Two prefix letters, six digits and one suffix letter: nine characters (else Length).
  return :length if s.length != 9

  # A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
  # never used because they are easily misread.
  first_ok = ->(c) { c >= "A" && c <= "Z" && !"DFIQUV".include?(c) }
  # Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
  # digits. Position 9: the suffix A, B, C or D.
  shape = first_ok.call(s[0]) &&
          first_ok.call(s[1]) &&
          s[1] != "O" &&
          is_digits(s[2...8]) &&
          s[8] >= "A" && s[8] <= "D"
  # Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
  # (the last is used for temporary numbers). A bad shape or one of these is Structure.
  return :structure if !shape || %w[BG GB KN NK NT TN ZZ].include?(s[0...2])

  # There is no check digit, so the shape is all that can be verified.
  nil
end
# TESTS
def test_covers_prose_example
  assert_kind "AB123456A", nil
end

# ==== danmark-personnummer
def validate_compact(s)
  # Only digits (else Characters), exactly ten (else Length).
  shape = check_digits(s, 10)
  return shape if shape

  # Positions 5-6 are the year within the century.
  yy = field(s[4...6])
  # Position 7, the first of the four serial digits, encodes the century.
  d7 = field(s[6...7])
  # CPR rules: 0-3 always the 1900s; 4 and 9 the 2000s for years 00-36 and the 1900s for
  # 37-99; 5-8 the 2000s for years 00-57 and the 1800s for 58-99.
  century =
    case d7
    when 0..3 then 1900
    when 4, 9 then yy <= 36 ? 2000 : 1900
    else yy <= 57 ? 2000 : 1800
    end
  # Positions 3-4 month and 1-2 day; the full date must exist (else Date). The last digit
  # (odd for men, even for women) is not a check digit for numbers issued since 2007, so
  # no checksum is enforced.
  is_calendar_date(century + yy, field(s[2...4]), field(s[0...2])) ? nil : :date
end
# TESTS
def test_checks_seventh_digit_century_matrix
  assert_kind "290200-4000", nil
  assert_kind "290200-0000", :date
  assert_kind "290258-5000", :date
  assert_kind "290240-9000", nil
end

# ==== espana-codigo-de-identificacion-fiscal
def validate_compact(s)
  # Only digits and upper-case letters may appear (else Characters).
  return :characters unless is_upper_alnum(s)
  # Eight digits plus one letter: nine characters (else Length).
  return :length if s.length != 9
  # Positions 1-8 must be digits and position 9 a letter (else Structure).
  return :structure if !is_digits(s[0...8]) || !(s[8] >= "A" && s[8] <= "Z")

  # The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
  # I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
  table = "TRWAGMYFPDXBNJZSQVHLCKE"
  # The eight-digit number modulo 23 picks the letter (always below 23).
  # Position 9 must be that letter; otherwise Checksum.
  table[number(s[0...8]) % 23] == s[8] ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "99111222J", nil
  assert_kind "99111222M", :checksum
end

# ==== nederland-burgerservice-nummer
def validate_compact(s)
  # Only digits (else Characters), exactly nine (else Length).
  shape = check_digits(s, 9)
  return shape if shape

  # Digit values (signed in Ruby, as the last digit has a negative weight).
  d = digits_of(s)
  # The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
  # ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
  sum = d.zip([9, 8, 7, 6, 5, 4, 3, 2, -1]).sum { |a, w| a * w }
  # The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
  # issued. Either failure is Checksum.
  (sum % 11).zero? && sum != 0 ? nil : :checksum
end
# TESTS
def test_checks_elfproef_and_rejects_all_zeros
  assert_kind "111222333", nil
  assert_kind "000000000", :checksum
  assert_kind "111222334", :checksum
end

# ==== luxembourg-matricule
def validate_compact(s)
  # Only digits (else Characters), exactly thirteen (else Length).
  shape = check_digits(s, 13)
  return shape if shape
  # Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
  # date must exist (else Date).
  return :date unless is_calendar_date(field(s[0...4]), field(s[4...6]), field(s[6...8]))

  # Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
  # together must pass the Luhn test.
  luhn = luhn_valid(s[0...12])
  # Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
  # digit), so it is tested on those eleven followed by the last digit.
  verhoeff = verhoeff_valid(s[0...11] + s[12..])
  # Both check digits must hold; either failing is Checksum.
  luhn && verhoeff ? nil : :checksum
end
# TESTS
def test_rejects_each_check_digit
  # The example with its Luhn digit (position 12) changed from 3 to 4.
  assert_kind "1893120105742", :checksum
  # The example with its Verhoeff digit (position 13) changed from 2 to 3.
  assert_kind "1893120105733", :checksum
  # Month 13 does not exist, so the date rule fires before either check digit.
  assert_kind "1893130105732", :date
end

def test_covers_worked_cases
  assert_kind "189312010573", :length
end
