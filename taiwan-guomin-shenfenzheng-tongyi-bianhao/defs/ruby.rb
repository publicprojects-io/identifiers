# ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
def validate_compact(s)
  # Only upper-case letters and digits occur; anything else is Characters.
  return :characters unless is_upper_alnum(s)
  # One letter and nine digits: ten characters.
  return :length unless s.length == 10
  # Position 1 is the letter of the city or county of first registration. Position 2 is the
  # sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
  # ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
  if !(s[0] >= "A" && s[0] <= "Z") || !%w[1 2 8 9].include?(s[1]) || !is_digits(s[1..])
    return :structure
  end

  # The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
  # and sit out of alphabetical order, I=34 and O=35).
  letters = "ABCDEFGHJKLMNPQRSTUVXYWZIO"
  # The two-digit code for the first letter (its index in that order plus 10).
  code = (letters.index(s[0]) || 0) + 10
  # The nine digits after the letter: sex digit, seven serial digits, check digit.
  d = digits_of(s[1..])
  # Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
  # eight digits, and 1 to the check digit d[8].
  sum = (code / 10) + ((code % 10) * 9) + weighted_sum(d, [8, 7, 6, 5, 4, 3, 2, 1]) + d[8]
  # The total must be a multiple of 10, else Checksum.
  (sum % 10).zero? ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "0123456789", :structure
  assert_kind "B123456789", :checksum
end
