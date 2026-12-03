# ==== canada-social-insurance-number
def validate_compact(s)
  # A SIN is exactly nine digits; anything else is Characters or Length.
  shape = check_digits(s, 9)
  return shape if shape

  # The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
  # nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
  luhn_valid(s) ? nil : :checksum
end
# TESTS
def test_checks_luhn_digit
  assert_kind "046 454 286", nil
  assert_kind "046 454 287", :checksum
end

# ==== australia-tax-file-number
def validate_compact(s)
  # Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
  shape = check_digits(s, 9)
  return shape if shape

  # The ATO scheme has no separate check-digit formula: each digit is multiplied by its
  # position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
  # total must be a multiple of 11. Otherwise the number is reported as Checksum.
  return nil if (weighted_sum(digits_of(s), [1, 4, 3, 7, 5, 8, 6, 9, 10]) % 11).zero?

  :checksum
end
# TESTS
def test_checks_nine_digit_weights
  assert_kind "123 456 782", nil
  assert_kind "123 456 78", :length
  assert_kind "123 456 783", :checksum
end

# ==== bharat-aadhaar
def validate_compact(s)
  # An Aadhaar number is always twelve digits.
  shape = check_digits(s, 12)
  return shape if shape

  # UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
  # issued, so it is reported as Structure.
  return :structure if s.start_with?("0", "1")

  # The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
  # every swap of adjacent digits. A failure is reported as Checksum.
  verhoeff_valid(s) ? nil : :checksum
end
# TESTS
def test_rejects_a_leading_one_and_a_wrong_check
  # A leading 1 is never issued, so the structure rule fires before the checksum is computed.
  assert_kind "1341 2341 2346", :structure
  # The example number with its last digit changed fails the Verhoeff check.
  assert_kind "2341 2341 2345", :checksum
end

# ==== chile-rol-unico-nacional
def validate_compact(s)
  # Character set: every character but the last is a digit (the RUT body), and the last is
  # the check character, a digit or the letter K standing for the value 10. (A non-ASCII
  # character fails here, so from now on s.length is the Rust byte length.)
  shape = s.match?(/\A[0-9]*[0-9K]\z/)
  # Any other character (a lower-case k included) is reported as Characters.
  return :characters unless shape
  # The body has one to eight digits, so with the check character the length is 2 to 9.
  return :length unless s.length.between?(2, 9)

  # Modulo 11 checksum: walk the body from its rightmost digit leftwards with the weights
  # 2 3 4 5 6 7, starting again at 2 after 7 (i % 6 cycles through the six weights).
  sum = digits_of(s[0...-1]).reverse.each_with_index.sum { |n, i| n * (2 + (i % 6)) }
  # The check value is 11 minus the remainder. Two values do not fit in one digit: 11 (a
  # remainder of 0) is written 0, and 10 is written K; 1 to 9 are written as that digit.
  n = 11 - (sum % 11)
  expected =
    case n
    when 11 then "0"
    when 10 then "K"
    else (48 + n).chr
    end
  # The computed character must equal the last character as given, else Checksum.
  expected == s[-1] ? nil : :checksum
end
# TESTS
def test_checks_short_body_and_k_or_zero_check
  assert_kind "1-9", nil
  assert_kind "100008-K", nil
  assert_kind "100002-0", nil
  assert_kind "100008-k", :characters
  assert_kind "12.345.678-0", :checksum
end

# ==== uruguay-cedula-de-identidad
def validate_compact(s)
  # Older cédulas have six body digits and newer ones seven; with the check digit that is
  # seven or eight digits in all.
  shape = check_digits(s, 7, 8)
  return shape if shape

  # The body is everything but the last (check) digit.
  body = digits_of(s[0...-1])
  # A six-digit body is left-padded with a zero so that it lines up with the seven weights.
  body.unshift(0) while body.length < 7
  # The check digit is 10 minus the weighted sum (weights 2 9 8 7 6 3 4) modulo 10; the outer
  # % 10 turns a result of 10 into 0.
  check = (10 - (weighted_sum(body, [2, 9, 8, 7, 6, 3, 4]) % 10)) % 10
  # Compare with the last digit as given; a mismatch is Checksum.
  check == number(s[-1..]) ? nil : :checksum
end
# TESTS
def test_checks_six_and_seven_digit_bodies
  assert_kind "1.234.567-2", nil
  assert_kind "123.456-1", nil
  assert_kind "123.456-2", :checksum
end

# ==== ecuador-cedula-de-identidad
def validate_compact(s)
  # A cédula is exactly ten digits.
  shape = check_digits(s, 10)
  return shape if shape

  d = digits_of(s)
  # Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
  # Ecuadorians registered abroad.
  province = field(s[0...2])
  # Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
  # the RUC numbering). A bad province or third digit is reported as Structure.
  return :structure if !(province.between?(1, 24) || province == 30) || d[2] > 5

  # Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
  # A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
  sum = d[0...9].each_with_index.sum do |n, i|
    # Even positions (first, third, ...) are doubled; odd positions are kept.
    product = n * (i.even? ? 2 : 1)
    # Reduce a product of 10 to 18 to its digit sum.
    product > 9 ? product - 9 : product
  end
  # The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
  (10 - (sum % 10)) % 10 == d[9] ? nil : :checksum
end
# TESTS
def test_checks_province_abroad_and_person_digit
  assert_kind "1710034065", nil
  assert_kind "3010034068", nil
  assert_kind "2510034065", :structure
  assert_kind "1760034065", :structure
  assert_kind "1710034066", :checksum
end

# ==== argentina-codigo-unico-de-identificacion-laboral
def validate_compact(s)
  # A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
  shape = check_digits(s, 11)
  return shape if shape

  # Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
  # yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
  return :structure unless %w[20 23 24 27 30 33 34].include?(s[0...2])

  d = digits_of(s)
  # Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
  # before the check digit). The check is 11 minus the remainder, with 11 written as 0.
  n = 11 - (weighted_sum(d, [5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11)
  check = n == 11 ? 0 : n
  # A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
  # 10 here means no valid number exists. Otherwise digit 11 must equal the check.
  check != 10 && check == d[10] ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "2012345678", :length
  assert_kind "00123456786", :structure
  assert_kind "30123456786", :checksum
end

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

# ==== south-africa-identity-number
def validate_compact(s)
  # A South African ID number is thirteen digits.
  shape = check_digits(s, 13)
  return shape if shape
  # Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
  # is not encoded, so 29 February is allowed in any year; an impossible day is Date.
  return :date unless is_month_day(field(s[2...4]), field(s[4...6]))
  # Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
  # Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
  return :structure unless %w[0 1].include?(s[10])

  # Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
  # check over the whole number; failure is Checksum.
  luhn_valid(s) ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "8001015009287", :structure
end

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

# ==== nihon-kojin-bango
def validate_compact(s)
  # An Individual Number (My Number) is twelve digits.
  shape = check_digits(s, 12)
  return shape if shape

  # The first eleven digits, read from the right (the digit next to the check first), are
  # weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
  sum = weighted_sum(digits_of(s[0...11]).reverse, [2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6])
  remainder = sum % 11
  # Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
  check = remainder <= 1 ? 0 : 11 - remainder
  # The twelfth digit must equal the computed check, else Checksum.
  check == number(s[11..]) ? nil : :checksum
end
# TESTS
def test_checks_remainders_zero_and_one
  assert_kind "1234 5678 9018", nil
  assert_kind "100000000080", nil
  assert_kind "100000000030", nil
  assert_kind "1234 5678 9019", :checksum
end

# ==== zhongguo-jumin-shenfenzheng-haoma
def validate_compact(s)
  # Character set: all digits, except that the last character (the check) may be X, which
  # stands for the value 10. Lower-case x or any other character is Characters. (A non-ASCII
  # character fails here, so from now on s.length is the Rust byte length.)
  return :characters unless s.match?(/\A[0-9]*[0-9X]\z/)
  # Only the current 18-character form is accepted (the old 15-digit form is not); else
  # Length.
  return :length unless s.length == 18
  # Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
  # full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
  # exactly; a date that does not exist is Date.
  return :date unless is_calendar_date(field(s[6...10]), field(s[10...12]), field(s[12...14]))

  # Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
  # MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
  weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]
  # The weighted sum modulo 11 selects the check character.
  index = weighted_sum(digits_of(s[0...17]), weights) % 11
  # Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
  # down to 2. The selected character must equal the 18th, else Checksum.
  "10X98765432"[index] == s[17] ? nil : :checksum
end

# The value exactly as given.
#
# @param value [String]
# @return [String]
def compact_unchecked(value)
  # The number has no separators to strip, so the value is used exactly as given.
  value
end
# TESTS
def test_covers_worked_cases
  assert_kind "01010519491231002X", :checksum
end

def test_checks_check_x_and_leap_years
  assert_kind "11010519491231002X", nil
  assert_kind "110105200002290021", nil
  assert_kind "11010519000229002X", :date
  assert_kind "11010519491231002x", :characters
  assert_kind "110105491231002", :length
end

# ==== yisrael-teudat-zehut
def validate_compact(s)
  # The full nine-digit form, including leading zeros, is required.
  shape = check_digits(s, 9)
  return shape if shape

  # A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
  total = digits_of(s).each_with_index.sum do |n, i|
    # Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
    product = n * (i.even? ? 1 : 2)
    # A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
    product > 9 ? product - 9 : product
  end
  # The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
  (total % 10).zero? ? nil : :checksum
end
# TESTS
def test_checks_nine_digits_and_luhn
  assert_kind "000000018", nil
  assert_kind "18", :length
  assert_kind "000000019", :checksum
end

# ==== iran-kod-e-melli
def validate_compact(s)
  # A national code is ten digits (the first three identify the issuing office).
  shape = check_digits(s, 10)
  return shape if shape
  # Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
  # common placeholder input, so ten identical digits are rejected as Structure.
  return :structure if s.each_char.all? { |c| c == s[0] }

  d = digits_of(s)
  # The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
  remainder = weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11
  # A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
  check = remainder < 2 ? remainder : 11 - remainder
  # The tenth digit must equal the computed check, else Checksum.
  check == d[9] ? nil : :checksum
end
# TESTS
def test_checks_repeated_digits_and_low_remainders
  assert_kind "0499370899", nil
  assert_kind "0499370090", nil
  assert_kind "0499370041", nil
  assert_kind "1111111111", :structure
  assert_kind "0499370890", :checksum
end

# ==== al-imarat-raqm-al-huwiyah
def validate_compact(s)
  # An Emirates ID number is fifteen digits: 784, a four-digit year, seven digits and a check.
  shape = check_digits(s, 15)
  return shape if shape
  # 784 is the ISO 3166-1 numeric code of the United Arab Emirates; every number starts with
  # it, so any other prefix is Structure.
  return :structure unless s.start_with?("784")

  # The fifteenth digit is a Luhn check over the whole number; failure is Checksum.
  luhn_valid(s) ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "084198012345678", :structure
  assert_kind "784098012345678", :checksum
end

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

# ==== prathet-thai-lek-prajam-tua-prachachon
def validate_compact(s)
  # A Thai national ID number is thirteen digits (the first gives the person's category).
  shape = check_digits(s, 13)
  return shape if shape

  d = digits_of(s)
  # The first twelve digits are weighted 13 down to 2 from the left.
  sum = weighted_sum(d, [13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2])
  # The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
  # It must equal the thirteenth digit, else Checksum.
  (11 - (sum % 11)) % 10 == d[12] ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "0101700203514", :checksum
end

# ==== australia-individual-healthcare-identifier
def validate_compact(s)
  # An IHI is sixteen digits, in the same format as a card number.
  shape = check_digits(s, 16)
  return shape if shape
  # 80036 is the Australian healthcare issuer prefix and the following 0 marks an
  # individual (providers and organisations use 1 and 2); any other start is Structure.
  return :structure unless s.start_with?("800360")

  # The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
  luhn_valid(s) ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "800360876543210", :length
  assert_kind "0003608765432109", :structure
  assert_kind "8003600765432109", :checksum
end

# ==== united-states-social-security-number
def validate_compact(s)
  # An SSN is nine digits.
  shape = check_digits(s, 9)
  return shape if shape

  # Digits 1-3 are the area number.
  area = field(s[0...3])
  # The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
  # (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
  # Structure; there is no checksum, so nothing else can be verified.
  if area.zero? || area == 666 || area >= 900 || s[3...5] == "00" || s[5..] == "0000"
    return :structure
  end

  nil
end
# TESTS
def test_checks_excluded_area_group_and_serial
  assert_kind "123-45-6789", nil
  assert_kind "000-45-6789", :structure
  assert_kind "666-45-6789", :structure
  assert_kind "900-45-6789", :structure
  assert_kind "123-00-6789", :structure
  assert_kind "123-45-0000", :structure
end

# ==== qazaqstan-zheke-saikestendiru-nomiri
def validate_compact(s)
  # An IIN is twelve digits.
  shape = check_digits(s, 12)
  return shape if shape

  d = digits_of(s)
  # Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else
  # Structure.
  return :structure unless d[6].between?(1, 6)

  # Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
  century = 1800 + ((d[6] - 1) / 2 * 100)
  # Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
  # date, leap years included, can be checked; an impossible date is Date.
  year = century + field(s[0...2])
  return :date unless is_calendar_date(year, field(s[2...4]), field(s[4...6]))

  # First pass: the first eleven digits weighted 1 to 11, modulo 11.
  check = weighted_sum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]) % 11
  # A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
  # (3 to 11, then 1, 2).
  check = weighted_sum(d, [3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2]) % 11 if check == 10
  # If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
  # the check. Either failure is Checksum.
  check != 10 && check == d[11] ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "050101300016", :checksum
end

# ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
def validate_compact(s)
  # The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
  # 31 December 1899 (the birth date), but that is not checked here.
  shape = check_digits(s, 10)
  return shape if shape

  # Ruby integers are signed, so the negative first weight needs no special type.
  d = digits_of(s)
  # The first nine digits weighted -1 5 7 9 4 6 10 5 7 (the sum stops after nine weights).
  sum = weighted_sum(d, [-1, 5, 7, 9, 4, 6, 10, 5, 7])
  # Ruby % with a positive divisor keeps the remainder in 0 to 10 even for a negative sum (as
  # Rust rem_euclid does); then modulo 10 turns 10 into 0. The result must equal the tenth
  # digit, else Checksum.
  sum % 11 % 10 == d[9] ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "300632185", :length
  assert_kind "0006321856", :checksum
end

# ==== as-saudiyah-raqm-al-huwiyah-al-wataniyah
def validate_compact(s)
  # Both the national ID and the iqama are ten digits.
  shape = check_digits(s, 10)
  return shape if shape
  # The first digit is the holder type: 1 for a Saudi citizen, 2 for a resident. Other
  # leading digits are not issued, so they are Structure.
  return :structure unless s.start_with?("1", "2")

  # The tenth digit is a Luhn check over the whole number; failure is Checksum.
  luhn_valid(s) ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "0000000008", :structure
  assert_kind "2000000008", :checksum
end

# ==== malaysia-kad-pengenalan
def validate_compact(s)
  # A MyKad number is twelve digits.
  shape = check_digits(s, 12)
  return shape if shape

  # Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
  # February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
  # digit odd for men) are not checked. An impossible date is Date.
  is_month_day(field(s[2...4]), field(s[4...6])) ? nil : :date
end
# TESTS
def test_checks_month_day_and_leap_day
  assert_kind "800101-14-5678", nil
  assert_kind "990229-14-5678", nil
  assert_kind "800230-14-5678", :date
end

# ==== indonesia-nomor-induk-kependudukan
def validate_compact(s)
  # A NIK is sixteen digits.
  shape = check_digits(s, 16)
  return shape if shape
  # Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
  # No province is numbered 00, so that start is Structure.
  return :structure if s.start_with?("00")

  # Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
  day = field(s[6...8])
  day -= 40 if day > 40
  # Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
  # must be possible in some year, else Date.
  is_month_day(field(s[8...10]), day) ? nil : :date
end
# TESTS
def test_covers_worked_cases
  assert_kind "0071014501800001", :structure
end
