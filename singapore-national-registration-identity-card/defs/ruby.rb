# ==== singapore-national-registration-identity-card
def validate_compact(s)
  # Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
  return :characters unless is_upper_alnum(s)
  # Prefix letter, seven digits and check letter: nine characters.
  return :length unless s.length == 9

  first = s[0]
  # Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
  # F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
  # position 9 is a letter. Characters in the wrong places are Structure.
  if !%w[S T F G].include?(first) || !is_digits(s[1...8]) || !(s[8] >= "A" && s[8] <= "Z")
    return :structure
  end

  # The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
  # from the 1900s series (S and F) for the same seven digits.
  offset = %w[T G].include?(first) ? 4 : 0
  # The seven digits are weighted 2 7 6 5 4 3 2 from the left.
  sum = weighted_sum(digits_of(s[1...8]), [2, 7, 6, 5, 4, 3, 2]) + offset
  # The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
  # (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
  table = %w[S T].include?(first) ? "JZIHGFEDCBA" : "XWUTRQPNMLK"
  # The looked-up letter must equal the ninth character, else Checksum.
  table[sum % 11] == s[8] ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "S1234567", :length
  assert_kind "01234567D", :structure
  assert_kind "F1234567D", :checksum
end
