# ==== hong-kong-identity-card
def validate_compact(s)
  # Only upper-case letters and digits remain once separators and brackets are removed.
  return :characters unless is_upper_alnum(s)

  # The number of leading letters: one for most cards, two for some later series.
  letters = s[/\A[A-Z]*/].length
  # The layout: one or two letters, then six digits, then the check character (a digit or
  # A for the value 10), so the total length is the letter count plus seven.
  shape = letters.between?(1, 2) &&
          s.length == letters + 7 &&
          is_digits(s[letters...(letters + 6)]) &&
          ((s[-1] >= "0" && s[-1] <= "9") || s[-1] == "A")
  # At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
  unless shape
    return s.length.between?(8, 9) ? :structure : :length
  end

  # Letter values: A is 10 through Z at 35.
  letter = ->(c) { c.ord - 65 + 10 }
  # The checksum always uses two letter slots. With one letter the empty first slot counts
  # as a space, value 36; with two letters both are converted. s[letters - 1] is the last
  # letter.
  values = [letters == 1 ? 36 : letter.call(s[0]), letter.call(s[letters - 1])]
  # Then the six digits, giving eight values in all.
  values.concat(digits_of(s[letters...(letters + 6)]))
  # The eight values are weighted 9 down to 2 from the left.
  sum = weighted_sum(values, [9, 8, 7, 6, 5, 4, 3, 2])
  # The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
  # 1 to 9 are written as that digit.
  n = 11 - (sum % 11)
  expected =
    case n
    when 11 then "0"
    when 10 then "A"
    else (48 + n).chr
    end
  # The computed character must equal the last character, else Checksum.
  expected == s[-1] ? nil : :checksum
end

# Separators and the brackets around the check digit removed; see compact.
#
# @param value [String]
# @return [String]
def compact_unchecked(value)
  # Remove the usual separators, then the brackets printed around the check digit, so
  # "A123456(3)" becomes "A1234563".
  strip_separators(value).delete("()")
end
# TESTS
def test_checks_one_and_two_letter_prefixes
  assert_kind "A123456(3)", nil
  assert_kind "AB123402(A)", nil
  assert_kind "A123404(0)", nil
  assert_kind "ABC12345(6)", :structure
  assert_kind "A123456(B)", :structure
  assert_kind "A123456(4)", :checksum
end
