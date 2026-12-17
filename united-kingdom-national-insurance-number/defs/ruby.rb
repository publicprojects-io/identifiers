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
