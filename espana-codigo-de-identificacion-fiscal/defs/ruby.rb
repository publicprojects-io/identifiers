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
