# ==== mexico-clave-unica-de-registro-de-poblacion
def validate_compact(s)
  # Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
  # else (lower case, spaces, punctuation) is Characters.
  return :characters unless s.match?(/\A[0-9A-Z\u00D1]+\z/)
  # Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters;
  # a Ruby String counts characters (code points), so s.length is the Rust chars().count().
  return :length unless s.length == 18
  # RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
  # real CURP is plain ASCII; a Ñ is reported as Structure. This also makes indexing safe.
  return :structure unless s.ascii_only?

  # Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
  # 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
  # consonants of the names (five letters together), 17 a digit or letter that tells apart
  # people with the same data (and marks the century), 18 the check digit.
  shape = is_upper(s[0...4]) &&
          is_digits(s[4...10]) &&
          %w[H M X].include?(s[10]) &&
          is_upper(s[11...16]) &&
          is_upper_alnum(s[16...17]) &&
          s[17] >= "0" && s[17] <= "9"
  # A character of the right kind in the wrong place is Structure.
  return :structure unless shape
  # Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
  # here, so 29 February is accepted for any year; an impossible day is Date.
  return :date unless is_month_day(field(s[6...8]), field(s[8...10]))

  # Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
  # 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
  value = lambda do |c|
    if c >= "0" && c <= "9"
      c.ord - 48
    elsif c >= "A" && c <= "N"
      c.ord - 65 + 10
    else
      c.ord - 65 + 11
    end
  end
  # The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
  sum = s[0...17].each_char.each_with_index.sum { |c, i| value.call(c) * (18 - i) }
  # The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
  (10 - (sum % 10)) % 10 == s[17].ord - 48 ? nil : :checksum
end

# The value exactly as given.
#
# @param value [String]
# @return [String]
def compact_unchecked(value)
  # A CURP has no separators to strip, so the value is used exactly as given.
  value
end
# TESTS
def test_covers_worked_cases
  assert_kind "GODE561231HDFRRN0", :length
  assert_kind "0ODE561231HDFRRN00", :structure
  assert_kind "GODE560231HDFRRN00", :date
  assert_kind "AODE561231HDFRRN00", :checksum
end

def test_checks_sex_letter_and_enye
  assert_kind "GODE560229XDFRRN04", nil
  assert_kind "GODE561231ÑDFRRN00", :structure
  assert_kind "GODE561231ZDFRRN00", :structure
end
