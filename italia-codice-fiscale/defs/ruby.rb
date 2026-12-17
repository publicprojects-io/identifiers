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
