# ==== slovensko-rodne-cislo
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
