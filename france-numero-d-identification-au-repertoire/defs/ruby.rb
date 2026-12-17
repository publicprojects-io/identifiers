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
