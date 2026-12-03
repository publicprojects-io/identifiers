# ==== aotearoa-national-health-index
def validate_compact(s)
  # The NHI alphabet: the 24 letters A to Z without I and O (too easily read as 1 and 0).
  # A letter's position in this table, plus one, is its value in the checksum (A=1, Z=24).
  letters = "ABCDEFGHJKLMNPQRSTUVWXYZ"
  # Anything other than digits and upper-case letters is a Characters error.
  return :characters unless is_upper_alnum(s)
  # Both formats are exactly seven characters long; anything else is a Length error.
  return :length if s.length != 7

  # True when the character is one of the 24 NHI letters (so I and O are rejected).
  letter = ->(c) { letters.include?(c) }
  # Both formats share the prefix: three NHI letters (0-2) then two digits (3-4). A wrong
  # character class here, or an I or O, is a Structure error.
  prefix = s[0...3].each_char.all? { |c| letter.call(c) } && is_digits(s[3...5])
  return :structure unless prefix
  # New format AAANNAX: positions 5 and 6 are letters. Its Modulus-23 check letter mapping
  # is unconfirmed, so the shape alone is accepted and no check is applied.
  return nil if letter.call(s[5]) && letter.call(s[6])
  # Otherwise this must be the original format AAANNNC: positions 5 (digit) and 6 (check
  # digit) are digits. A mix such as one letter and one digit fits neither format.
  return :structure unless is_digits(s[5...7])

  # Value of one character: a letter is its 1-based position in the alphabet, a digit its
  # face value. Only letters and digits can reach here.
  value = lambda do |c|
    i = letters.index(c)
    i ? i + 1 : c.ord - 48
  end
  # Values of the six payload characters (positions 0-5), weighted 7 6 5 4 3 2, mod 11.
  values = s[0...6].each_char.map { |c| value.call(c) }
  remainder = weighted_sum(values, [7, 6, 5, 4, 3, 2]) % 11
  # A remainder of 0 would need a check of 11, which cannot be written; such numbers are
  # never issued, so this is reported as a Checksum error.
  return :checksum if remainder.zero?

  # The check digit is 11 minus the remainder, with 10 written as 0 (hence the % 10); it
  # must equal the last digit, else a Checksum error.
  (11 - remainder) % 10 == s[6].ord - 48 ? nil : :checksum
end
# TESTS
def test_checks_the_original_format
  # A valid original-format number whose check digit matches.
  assert_kind "ZZZ0024", nil
  # Another valid number with ordinary letters, from the published test range.
  assert_kind "ABC1235", nil
  # The same payload as a valid number with a wrong final digit fails the check.
  assert_kind "ZZZ0017", :checksum
  # The letter I is not in the NHI alphabet, so the shape is wrong.
  assert_kind "ZZI0016", :structure
  # Lower-case letters are not accepted.
  assert_kind "zzz0016", :characters
end

def test_accepts_the_new_format_shape
  # AAANNAX: the new format is accepted on shape alone.
  assert_kind "ABC12DV", nil
  # A letter then a digit at the end fits neither format.
  assert_kind "ABC12D1", :structure
  # The letter O is excluded from the alphabet in the new format too.
  assert_kind "ABC12OV", :structure
end

def test_covers_worked_cases
  assert_kind "ZZZ001", :length
end

# ==== brasil-cartao-nacional-de-saude
def validate_compact(s)
  # Digits only (else Characters) and exactly fifteen of them (else Length).
  shape = check_digits(s, 15)
  return shape if shape
  # The first digit tells the card type: 1 or 2 for a definitive card, 7, 8 or 9 for a
  # provisional one. Any other leading digit is not issued, so it is a Structure error.
  return :structure unless %w[1 2 7 8 9].include?(s[0])

  # Weights 15, 14, ..., 1 for positions 0 to 14; the check digit is folded into the sum.
  weights = (1..15).to_a.reverse
  # A valid CNS makes the weighted sum divisible by 11; otherwise a Checksum error.
  (weighted_sum(digits_of(s), weights) % 11).zero? ? nil : :checksum
end
# TESTS
def test_checks_the_weighted_sum
  # Changing the last digit of a valid number breaks the multiple-of-11 sum.
  assert_kind "700000000000006", :checksum
  # A leading 3 is not a card type that is issued.
  assert_kind "300000000000005", :structure
end

def test_covers_worked_cases
  assert_kind "70000000000000", :length
end

# ==== cesko-cestovni-pas
def validate_compact(s)
  # Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
  # applied because none is published.
  check_digits(s, 8, 9)
end
# TESTS
def test_covers_worked_cases
  assert_kind "1234567", :length
end

# ==== kypros-national-passport-number
def validate_compact(s)
  # Only digits and upper-case letters may appear; anything else is a Characters error.
  return :characters unless is_upper_alnum(s)

  # The series letter fixes the expected length: E (pre-2010) is 7 characters, K
  # (biometric) is 9. Any other first character is not a known series: Structure.
  ok =
    case s[0]
    when "E" then s.length == 7
    when "K" then s.length == 9
    else return :structure
    end
  # A known series letter with the other series' length (or any other length) is Length.
  return :length unless ok

  # Everything after the series letter must be digits. No check digit is applied because
  # none is published.
  is_digits(s[1..]) ? nil : :structure
end
# TESTS
def test_accepts_both_generations
  # An older E-series passport number of seven characters.
  assert_kind "E123456", nil
  # An E-series number with the K-series length is rejected on length.
  assert_kind "E12345678", :length
  # X is not a passport series letter.
  assert_kind "X1234567", :structure
end

# ==== ellada-dematerialised-securities-system
def validate_compact(s)
  # Format only: ten digits. No check digit is applied because none is published.
  check_digits(s, 10)
end
# TESTS
def test_covers_worked_cases
  assert_kind "123456789", :length
end

# ==== espana-tarjeta-sanitaria-individual
def validate_compact(s)
  # Regional layouts differ, so only the character set is common: digits and upper-case
  # letters, else a Characters error.
  return :characters unless is_upper_alnum(s)

  # Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
  # digit is applied because no common one is published.
  (8..16).cover?(s.length) ? nil : :length
end
# TESTS
def test_covers_worked_cases
  assert_kind "00000000000000000000", :length
end

# ==== eire-individual-health-identifier
def validate_compact(s)
  # Format only: ten digits. No check digit is applied because the HSE publishes none.
  check_digits(s, 10)
end
# TESTS
def test_covers_worked_cases
  assert_kind "123456789", :length
end

# ==== liechtenstein-national-identity-card-number
def validate_compact(s)
  # Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
  # The error reported is the one from the 2+9 attempt. No check digit is published.
  return nil if letters_then_digits(s, 2, 8).nil?

  letters_then_digits(s, 2, 9)
end

# Checks that +s+ is exactly +letters+ upper-case letters followed by +digits+ digits: a
# non-alphanumeric or lower-case character is +:characters+, the wrong total length is
# +:length+, and letters and digits in the wrong places are +:structure+.
#
# @param s [String]
# @param letters [Integer]
# @param digits [Integer]
# @return [Symbol, nil]
def letters_then_digits(s, letters, digits)
  # Reject anything outside digits and upper-case letters first.
  return :characters unless is_upper_alnum(s)
  # The total length is fixed by the layout.
  return :length if s.length != letters + digits

  # The prefix must be all letters and the rest all digits.
  is_upper(s[0...letters]) && is_digits(s[letters..]) ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "ID0221435860", :length
  assert_kind "0D022143586", :structure
end

# ==== liechtenstein-passport-number
def validate_compact(s)
  # Format only: one letter then five digits. No check digit is applied because none is
  # published.
  letters_then_digits(s, 1, 5)
end

# Checks that +s+ is exactly +letters+ upper-case letters followed by +digits+ digits: a
# non-alphanumeric or lower-case character is +:characters+, the wrong total length is
# +:length+, and letters and digits in the wrong places are +:structure+.
#
# @param s [String]
# @param letters [Integer]
# @param digits [Integer]
# @return [Symbol, nil]
def letters_then_digits(s, letters, digits)
  # Reject anything outside digits and upper-case letters first.
  return :characters unless is_upper_alnum(s)
  # The total length is fixed by the layout.
  return :length if s.length != letters + digits

  # The prefix must be all letters and the rest all digits.
  is_upper(s[0...letters]) && is_digits(s[letters..]) ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "R0053", :length
  assert_kind "000536", :structure
end

# ==== portugal-passaporte
def validate_compact(s)
  # Format only: one letter then six digits. No check digit is applied because none is
  # published.
  letters_then_digits(s, 1, 6)
end

# Checks that +s+ is exactly +letters+ upper-case letters followed by +digits+ digits: a
# non-alphanumeric or lower-case character is +:characters+, the wrong total length is
# +:length+, and letters and digits in the wrong places are +:structure+.
#
# @param s [String]
# @param letters [Integer]
# @param digits [Integer]
# @return [Symbol, nil]
def letters_then_digits(s, letters, digits)
  # Reject anything outside digits and upper-case letters first.
  return :characters unless is_upper_alnum(s)
  # The total length is fixed by the layout.
  return :length if s.length != letters + digits

  # The prefix must be all letters and the rest all digits.
  is_upper(s[0...letters]) && is_digits(s[letters..]) ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "C12345", :length
  assert_kind "0123456", :structure
end

# ==== romania-pasaport
def validate_compact(s)
  # Format only: two letters then six digits. No check digit is applied because none is
  # published.
  letters_then_digits(s, 2, 6)
end

# Checks that +s+ is exactly +letters+ upper-case letters followed by +digits+ digits: a
# non-alphanumeric or lower-case character is +:characters+, the wrong total length is
# +:length+, and letters and digits in the wrong places are +:structure+.
#
# @param s [String]
# @param letters [Integer]
# @param digits [Integer]
# @return [Symbol, nil]
def letters_then_digits(s, letters, digits)
  # Reject anything outside digits and upper-case letters first.
  return :characters unless is_upper_alnum(s)
  # The total length is fixed by the layout.
  return :length if s.length != letters + digits

  # The prefix must be all letters and the rest all digits.
  is_upper(s[0...letters]) && is_digits(s[letters..]) ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "AB12345", :length
  assert_kind "0B123456", :structure
end

# ==== slovensko-pas
def validate_compact(s)
  # Format only: two letters then seven digits. No check digit is applied because none is
  # published.
  letters_then_digits(s, 2, 7)
end

# Checks that +s+ is exactly +letters+ upper-case letters followed by +digits+ digits: a
# non-alphanumeric or lower-case character is +:characters+, the wrong total length is
# +:length+, and letters and digits in the wrong places are +:structure+.
#
# @param s [String]
# @param letters [Integer]
# @param digits [Integer]
# @return [Symbol, nil]
def letters_then_digits(s, letters, digits)
  # Reject anything outside digits and upper-case letters first.
  return :characters unless is_upper_alnum(s)
  # The total length is fixed by the layout.
  return :length if s.length != letters + digits

  # The prefix must be all letters and the rest all digits.
  is_upper(s[0...letters]) && is_digits(s[letters..]) ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "AB123456", :length
  assert_kind "0B1234567", :structure
end

# ==== lietuva-pasas
def validate_compact(s)
  # Format only: eight digits. No check digit is applied because none is published.
  check_digits(s, 8)
end
# TESTS
def test_covers_worked_cases
  assert_kind "1234567", :length
end

# ==== malta-national-identification-number
def validate_compact(s)
  # Only digits and upper-case letters may appear; anything else is a Characters error.
  return :characters unless is_upper_alnum(s)
  # Seven digits plus one suffix letter make eight characters.
  return :length if s.length != 8

  # Positions 0-6 must be digits and position 7 one of the eight registration suffix
  # letters; any other letter there is a Structure error. No check digit is applied because
  # none is published.
  is_digits(s[0...7]) && "ABGHLMPZ".include?(s[7]) ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "0123456", :length
  assert_kind "A123456M", :structure
end

# ==== malta-passport-number
def validate_compact(s)
  # Format only: seven digits. No check digit is applied because none is published.
  check_digits(s, 7)
end
# TESTS
def test_covers_worked_cases
  assert_kind "123456", :length
end

# ==== nederland-paspoort-nummer
def validate_compact(s)
  # Dutch passports and identity cards share one document-number layout.
  dutch_document_number(s)
end

# Checks the Dutch travel-document number layout: nine digits or upper-case letters (else
# +:characters+ or +:length+), two letters first, a digit last, and no letter O anywhere (else
# +:structure+). No check digit is published, so none is applied.
#
# @param s [String]
# @return [Symbol, nil]
def dutch_document_number(s)
  # Only digits and upper-case letters may appear.
  return :characters unless is_upper_alnum(s)
  # The document number is always nine characters.
  return :length if s.length != 9

  # Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
  # letter O is never issued so it cannot be confused with the digit 0.
  shape = is_upper(s[0...2]) && s[8] >= "0" && s[8] <= "9" && !s.include?("O")
  # Any deviation from that layout is a Structure error.
  shape ? nil : :structure
end
# TESTS
def test_rejects_the_letter_o
  # The letter O is never used in a document number.
  assert_kind "SPOCI2014", :structure
  # The second character must be a letter, not a digit.
  assert_kind "S1ECI2014", :structure
  # The last character must be a digit.
  assert_kind "SPECI201X", :structure
end

def test_covers_worked_cases
  assert_kind "SPECI201", :length
end

# ==== nederland-identiteitskaart-nummer
def validate_compact(s)
  # Identity cards use the same document-number layout as Dutch passports.
  dutch_document_number(s)
end

# Checks the Dutch travel-document number layout: nine digits or upper-case letters (else
# +:characters+ or +:length+), two letters first, a digit last, and no letter O anywhere (else
# +:structure+). No check digit is published, so none is applied.
#
# @param s [String]
# @return [Symbol, nil]
def dutch_document_number(s)
  # Only digits and upper-case letters may appear.
  return :characters unless is_upper_alnum(s)
  # The document number is always nine characters.
  return :length if s.length != 9

  # Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
  # letter O is never issued so it cannot be confused with the digit 0.
  shape = is_upper(s[0...2]) && s[8] >= "0" && s[8] <= "9" && !s.include?("O")
  # Any deviation from that layout is a Structure error.
  shape ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "IZR12345", :length
  assert_kind "0ZR123456", :structure
end

# ==== pilipinas-philhealth-identification-number
def validate_compact(s)
  # Format only: twelve digits. No check digit is applied because PhilHealth publishes none.
  check_digits(s, 12)
end
# TESTS
def test_covers_worked_cases
  assert_kind "12345678901", :length
end

# ==== hanguk-jumin-deungnok-beonho
def validate_compact(s)
  # Digits only (else Characters), thirteen of them (else Length).
  shape = check_digits(s, 13)
  return shape if shape

  # Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
  # 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
  century =
    case s[6]
    when "9", "0" then 1800
    when "1", "2", "5", "6" then 1900
    else 2000
    end
  # Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
  # must exist, else a Date error. The legacy check digit is not applied because numbers
  # issued since October 2020 no longer satisfy it.
  is_calendar_date(century + field(s[0...2]), field(s[2...4]), field(s[4...6])) ? nil : :date
end
# TESTS
def test_uses_the_century_digit
  # Century digit 3 means 2000, a leap year, so 29 February exists.
  assert_kind "000229-3000000", nil
  # Century digit 1 means 1900, not a leap year, so 29 February does not exist.
  assert_kind "000229-1000000", :date
end

def test_covers_worked_cases
  assert_kind "800101123456", :length
end

# ==== misr-al-raqm-al-qawmi
def validate_compact(s)
  # Governorate codes used in the national ID: 01-04 are the urban governorates (Cairo,
  # Alexandria, Port Said, Suez), 11-19 Lower Egypt, 21-29 Upper Egypt, 31-35 the frontier
  # governorates, and 88 for people born abroad.
  governorates = [
    1, 2, 3, 4, 11, 12, 13, 14, 15, 16, 17, 18, 19, 21, 22, 23, 24, 25, 26, 27, 28, 29,
    31, 32, 33, 34, 35, 88
  ]
  # Digits only (else Characters), fourteen of them (else Length).
  shape = check_digits(s, 14)
  return shape if shape

  # Position 0 is the century of birth: 2 for 1900-1999, 3 for 2000-2099. Other values are
  # not issued, so they are a Structure error.
  century =
    case s[0]
    when "2" then 1900
    when "3" then 2000
    else return :structure
    end
  # Positions 1-6 are YYMMDD; combined with the century they must be a real date.
  date = is_calendar_date(century + field(s[1...3]), field(s[3...5]), field(s[5...7]))
  return :date unless date

  # Positions 7-8 are the governorate of birth, which must be in the table. The serial
  # (9-12) is free and the final digit is not checked because its algorithm is unpublished.
  governorates.include?(field(s[7...9])) ? nil : :structure
end
# TESTS
def test_checks_century_date_and_governorate
  # Century digit 1 is not issued.
  assert_kind "19001011234567", :structure
  # 30 February 1990 is not a real date.
  assert_kind "29002301234567", :date
  # Governorate 99 does not exist.
  assert_kind "29001019934567", :structure
end

def test_covers_worked_cases
  assert_kind "2900101123456", :length
end

# ==== viet-nam-can-cuoc-cong-dan
def validate_compact(s)
  # Format only: twelve digits. No check digit is applied because none is published.
  check_digits(s, 12)
end
# TESTS
def test_covers_worked_cases
  assert_kind "00108012345", :length
end

# ==== pakistan-computerized-national-identity-card
def validate_compact(s)
  # Digits only (else Characters), thirteen of them (else Length).
  shape = check_digits(s, 13)
  return shape if shape

  # Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
  # they are a Structure error. There is no check digit to apply.
  s[0] >= "1" && s[0] <= "7" ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "352021234567", :length
  assert_kind "0520212345671", :structure
end

# ==== colombia-cedula-de-ciudadania
def validate_compact(s)
  # Format only: 6 to 10 digits once the dots are removed. There is no check digit.
  check_digits(s, 6, 7, 8, 9, 10)
end
# TESTS
def test_covers_worked_cases
  assert_kind "10203040500", :length
end

# ==== nigeria-national-identification-number
def validate_compact(s)
  # Format only: eleven digits. No check digit is applied because none is published.
  check_digits(s, 11)
end
# TESTS
def test_covers_worked_cases
  assert_kind "1234567890", :length
end

# ==== peru-documento-nacional-de-identidad
def validate_compact(s)
  # Only digits and upper-case letters may appear (the check character can be a letter).
  return :characters unless is_upper_alnum(s)
  # Eight digits alone, or eight digits plus the check character.
  return :length if s.length != 8 && s.length != 9
  # The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
  # Characters because the number part allows only digits.
  return :characters unless is_digits(s[0...8])
  # Without the optional check character there is nothing more to verify.
  return nil if s.length == 8

  # r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
  # the two equivalent check tables below.
  r = weighted_sum(digits_of(s[0...8]), [3, 2, 7, 6, 5, 4, 3, 2]) % 11
  check = s[8]
  # The check may be printed as a digit (table 65432110987) or as a letter (table
  # KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
  "65432110987"[r] == check || "KJIHGFEDCBA"[r] == check ? nil : :checksum
end
# TESTS
def test_accepts_with_or_without_the_check_character
  # The bare eight-digit number has no check to fail.
  assert_kind "10117410", nil
  # The letter form of the check character is accepted (G pairs with digit 2).
  assert_kind "10117410-G", nil
  # A wrong check digit is rejected.
  assert_kind "10117410-3", :checksum
end

def test_covers_worked_cases
  assert_kind "1011741020", :length
end

# ==== republica-dominicana-cedula-de-identidad-y-electoral
def validate_compact(s)
  # Format only: eleven digits. The Luhn check is not enforced here because some valid early
  # cédulas fail it; luhn_check_passes exposes it as an advisory check instead.
  check_digits(s, 11)
end

# True when the cédula, separators ignored, passes the Luhn check. A failure is a warning,
# not a rejection: a few early numbers fail it and are still valid.
#
# @example
#   PublicProjects::RepublicaDominicanaCedulaDeIdentidadYElectoral
#     .luhn_check_passes("001-1391820-5") # => true
#
# @param value [String]
# @return [Boolean]
# @raise [TypeError] if +value+ is not a String.
def luhn_check_passes(value)
  # Strip the dashes, then run the standard Luhn check over all eleven digits.
  luhn_valid(compact(value))
end
# TESTS
def test_luhn_is_advisory
  # A number failing Luhn is still accepted by validate.
  assert_kind "001-1391820-4", nil
  # The advisory check reports the Luhn failure.
  refute ID.luhn_check_passes("001-1391820-4")
  assert ID.luhn_check_passes("001-1391820-5")
  refute ID.luhn_check_passes("")
  assert_raises(TypeError) { ID.luhn_check_passes(nil) }
end

def test_covers_worked_cases
  assert_kind "0011391820", :length
end

# ==== costa-rica-cedula-de-identidad
def validate_compact(s)
  # Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
  # (else Length).
  shape = check_digits(s, 9, 10)
  return shape if shape

  # Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
  # with 0 has no place for its extra digit, so it is a Structure error.
  if s.length == 10
    return :structure unless s.start_with?("0")

    s = s[1..]
  end
  # The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
  # is no check digit to apply.
  s.start_with?("0") ? :structure : nil
end

# The written form P-TTTT-AAAA zero-padded to nine digits, or any other form with its
# separators removed.
#
# @param value [String]
# @return [String]
def compact_unchecked(value)
  # Trim white space as Rust's str::trim does (the Unicode White_Space set); Ruby's strip
  # removes ASCII white space and NUL only, so the exact set is spelled out.
  white = /[\t\n\v\f\r \u0085\u00a0\u1680\u2000-\u200a\u2028\u2029\u202f\u205f\u3000]/
  trimmed = value.sub(/\A#{white}+/, "").sub(/#{white}+\z/, "")
  # Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout
  # (the -1 keeps trailing empty parts, as Rust's split does).
  parts = trimmed.split("-", -1)
  # Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
  # at most four digits each (the leading zeros are often omitted when written).
  if parts.length == 3 && parts.all? { |p| is_digits(p) } && parts[0].length == 1 &&
     parts[1].length <= 4 && parts[2].length <= 4
    # Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
    return parts[0] + parts[1].rjust(4, "0") + parts[2].rjust(4, "0")
  end

  # Any other written form: just remove separators and let validate_compact judge it.
  strip_separators(value)
end
# TESTS
def test_reads_the_dashed_form
  # The dashed form with short parts is zero-padded to nine digits.
  assert_equal "106130584", ID.compact("1-613-584")
  # That padded form is then accepted.
  assert_kind "1-613-584", nil
  # Unicode White_Space around the dashed form is trimmed; U+001C is not White_Space.
  assert_equal "106130584", ID.compact("\u00a01-613-584\u3000")
  assert_kind "\u00a01-613-584\u3000", nil
  assert_kind "\u001c1-613-584", :characters
  # The ten-digit form with a leading zero is accepted.
  assert_kind "0106130584", nil
  # After the leading zero is dropped, province 0 remains, which does not exist.
  assert_kind "0006130584", :structure
end

def test_covers_worked_cases
  assert_kind "10613058", :length
end

# ==== guatemala-codigo-unico-de-identificacion
def validate_compact(s)
  # Number of municipalities in each of the 22 departments, indexed by department code
  # minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
  municipalities = [
    17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17
  ]
  # Digits only (else Characters), thirteen of them (else Length).
  shape = check_digits(s, 13)
  return shape if shape

  # Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
  # (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
  department = field(s[9...11])
  municipality = field(s[11...13])
  # Look up the municipality count for the department; department 00 underflows and codes
  # above 22 fall off the table, both reported as Structure.
  return :structure if department < 1 || department > municipalities.length

  count = municipalities[department - 1]
  # The municipality must be 01 up to that department's count, else Structure.
  (1..count).cover?(municipality) ? nil : :structure
end
# TESTS
def test_checks_department_and_municipality
  # Department 23 does not exist.
  assert_kind "2643138602301", :structure
  # Department 01 has only 17 municipalities, so 18 is out of range.
  assert_kind "2643138600118", :structure
  # Municipality 17, the last one in department 01, is accepted.
  assert_kind "2643138600117", nil
end

def test_covers_worked_cases
  assert_kind "264313860010", :length
end

# ==== mauritius-national-identity-card-number
def validate_compact(s)
  # The checksum alphabet: a character's value is its index here (0-9 then A=10 to Z=35).
  # Only the first 17 entries (0-9, A-G) can appear as a check character.
  alphabet = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
  # Only digits and upper-case letters may appear.
  return :characters unless is_upper_alnum(s)
  # Letter + DDMMYY + six-digit serial + check character = 14.
  return :length if s.length != 14
  # Position 0 is the surname initial (a letter); positions 1-12 (date and serial) are
  # digits. Anything else is a Structure error.
  return :structure unless is_upper(s[0]) && is_digits(s[1...13])
  # Positions 1-2 are the day and 3-4 the month. The century of YY is unknown, so only the
  # month-day pair is checked (29 February always allowed); else a Date error.
  return :date unless is_month_day(field(s[3...5]), field(s[1...3]))

  # Value of a character: its index in the alphabet (always found, since s is upper alnum).
  value = ->(c) { alphabet.index(c) || 0 }
  # Weighted sum of positions 0-12 with weights 14 down to 2.
  sum = s[0...13].each_char.each_with_index.sum { |c, i| value.call(c) * (14 - i) }
  # The check index is (17 - sum mod 17) mod 17, so a sum divisible by 17 gives 0, not 17.
  index = (17 - (sum % 17)) % 17
  # The last character (position 13) must be the alphabet's character at that index, else a
  # Checksum error.
  alphabet[index] == s[13] ? nil : :checksum
end
# TESTS
def test_checks_date_and_check_character
  # A wrong check character is rejected.
  assert_kind "J0101801234566", :checksum
  # Day 32 is not a real day of the month.
  assert_kind "J3201801234565", :date
end

def test_covers_worked_cases
  assert_kind "J010180123456", :length
  assert_kind "00101801234565", :structure
end

# ==== ghana-card-personal-identification-number
def validate_compact(s)
  # Only digits and upper-case letters may appear once the hyphens are removed.
  return :characters unless is_upper_alnum(s)
  # Three letters + 8 to 10 digits + one check character gives 12 to 14 characters.
  return :length unless (12..14).cover?(s.length)

  # Positions 0-2 are the country prefix (letters) and everything up to the last character
  # is digits. The final character is left unchecked because its algorithm is unpublished.
  is_upper(s[0...3]) && is_digits(s[3...(s.length - 1)]) ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "00000000000000000000", :length
  assert_kind "0HA1234567891", :structure
end

# ==== ityopya-fayda-identification-number
def validate_compact(s)
  # Format only: twelve digits. No check digit is applied because none is published.
  check_digits(s, 12)
end
# TESTS
def test_covers_worked_cases
  assert_kind "12345678901", :length
end

# ==== bangladesh-national-identity-card
def validate_compact(s)
  # Format only: 10, 13 or 17 digits, one per card generation. No check digit is applied
  # because none is published.
  check_digits(s, 10, 13, 17)
end
# TESTS
def test_covers_worked_cases
  assert_kind "123456789", :length
end

# ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
def validate_compact(s)
  # Digits only (else Characters), fourteen of them (else Length).
  shape = check_digits(s, 14)
  return shape if shape

  # Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
  # other values are a Structure error. No check digit is applied because none is published.
  s[0] >= "1" && s[0] <= "6" ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "3123456789012", :length
  assert_kind "01234567890123", :structure
end

# ==== sri-lanka-national-identity-card
def validate_compact(s)
  # Only digits and upper-case letters may appear (the old form ends in V or X).
  return :characters unless is_upper_alnum(s)

  # Pick out the three-digit day-of-year field according to the form:
  # old form (10): YY at 0-1, day at 2-4, then serial, check digit and V/X at position 9;
  # new form (12): YYYY at 0-3, day at 4-6. A right length with the wrong shape is Structure;
  # any other length is Length.
  day =
    if s.length == 10 && is_digits(s[0...9]) && %w[V X].include?(s[9])
      field(s[2...5])
    elsif s.length == 12 && is_digits(s)
      field(s[4...7])
    elsif s.length == 10 || s.length == 12
      return :structure
    else
      return :length
    end
  # The day is 1-366 for a man or 501-866 for a woman (500 added); anything else is a Date
  # error. No check digit is applied because none is published.
  (1..366).cover?(day) || (501..866).cover?(day) ? nil : :date
end
# TESTS
def test_accepts_both_forms
  # The twelve-digit form issued since 2016.
  assert_kind "197419202757", nil
  # Day 399 falls between the male and female ranges.
  assert_kind "743992757V", :date
  # The old form must end in V or X.
  assert_kind "742192757Q", :structure
end

def test_covers_worked_cases
  assert_kind "742192757", :length
end
