# ==== al-jazair-al-raqm-al-tarifi-al-watani
def validate_compact(s)
  # Format only: eighteen digits. The control key is not checked because its algorithm is
  # not published.
  check_digits(s, 18)
end
# TESTS
def test_covers_worked_cases
  assert_kind "10900160123456001", :length
end

# ==== al-kuwayt-al-raqm-al-madani
def validate_compact(s)
  # A Civil ID number is twelve digits.
  shape = check_digits(s, 12)
  return shape if shape

  d = digits_of(s)
  # The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
  # is a Structure error.
  return :structure unless (2..3).cover?(d[0])

  # Map 2 to 1900 and 3 to 2000.
  century = 1700 + (d[0] * 100)
  # Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
  return :date unless is_calendar_date(century + field(s[1...3]), field(s[3...5]), field(s[5...7]))

  # The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
  check = 11 - (weighted_sum(d, [2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]) % 11)
  # A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
  # digit must equal it. Either failure is Checksum.
  check < 10 && check == d[11] ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "29001150123", :length
  assert_kind "190011501239", :structure
  assert_kind "290013501239", :date
  assert_kind "290011501238", :checksum
  assert_kind "290011501247", nil
  assert_kind "000000000027", :structure
end

# ==== al-urdun-al-raqm-al-watani
def validate_compact(s)
  # Format only: ten digits. No check digit is applied because none is published.
  check_digits(s, 10)
end
# TESTS
def test_covers_worked_cases
  assert_kind "957101234", :length
end

# ==== angola-bilhete-de-identidade
def validate_compact(s)
  # Only digits and upper-case letters may appear once separators are removed.
  return :characters unless is_upper_alnum(s)
  # Nine digits, two characters and three digits make fourteen.
  return :length if s.length != 14

  # Positions 0-8 and 11-13 are digits; positions 9-10 may be letters or digits (the law
  # calls them alphanumeric). A letter elsewhere is a Structure error.
  is_digits(s[0...9]) && is_digits(s[11..]) ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "000000000LA00", :length
  assert_kind "00000000ALA000", :structure
  assert_kind "000000000LA00A", :structure
  assert_kind "12345678901000", nil
end

# ==== azerbaycan-ferdi-identifikasiya-nomresi
def validate_compact(s)
  # Only digits and upper-case letters may appear.
  return :characters unless is_upper_alnum(s)
  # A FIN is exactly seven characters.
  return :length if s.length != 7

  # The letter O is never issued, to avoid confusion with the digit 0: Structure.
  s.include?("O") ? :structure : nil
end
# TESTS
def test_covers_worked_cases
  assert_kind "5VBK5V", :length
  assert_kind "5VBK5VO", :structure
  assert_kind "5VBK5V0", nil
end

# ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
def validate_compact(s)
  # A VOEN is ten digits.
  shape = check_digits(s, 10)
  return shape if shape

  # The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
  # The ninth digit is not checked because its algorithm is not published.
  %w[1 2].include?(s[9]) ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "140005742", :length
  assert_kind "1400057423", :structure
  assert_kind "1525855852", nil
end

# ==== bharat-ayushman-bharat-health-account-number
def validate_compact(s)
  # Format only: fourteen digits. No check digit is applied because none is published.
  check_digits(s, 14)
end
# TESTS
def test_covers_worked_cases
  assert_kind "1234567890123", :length
end

# ==== bharat-permanent-account-number
def validate_compact(s)
  # Only digits and upper-case letters may appear.
  return :characters unless is_upper_alnum(s)
  # A PAN is exactly ten characters.
  return :length if s.length != 10
  # Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
  return :structure unless is_upper(s[0...5]) && is_digits(s[5...9]) && is_upper(s[9..])

  # Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
  # Either failure is Structure. The check letter is not checked.
  "ABCFGHJLPT".include?(s[3]) && field(s[5...9]) != 0 ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "ABCPE1234", :length
  assert_kind "ABCPE12345", :structure
  assert_kind "ABCXE1234F", :structure
  assert_kind "ABCPE0000F", :structure
  assert_kind "ABCCE1234F", nil
end

# ==== kenya-kra-personal-identification-number
def validate_compact(s)
  # Only digits and upper-case letters may appear.
  return :characters unless is_upper_alnum(s)
  # A KRA PIN is exactly eleven characters.
  return :length if s.length != 11

  # Position 0 is A (individual) or P (entity), positions 1-9 digits and position 10 a
  # letter; anything else is Structure.
  %w[A P].include?(s[0]) && is_digits(s[1...10]) && is_upper(s[10]) ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "A12345678Z", :length
  assert_kind "B123456789Z", :structure
  assert_kind "A1234567890", :structure
  assert_kind "P051234567Q", nil
end

# ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
def validate_compact(s)
  # A personal identification number (PIN) is fourteen digits.
  shape = check_digits(s, 14)
  return shape if shape
  # The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
  # Structure.
  return :structure unless %w[1 2].include?(s[0])

  # Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
  # digit is not checked because its algorithm is not published.
  is_calendar_date(field(s[5...9]), field(s[3...5]), field(s[1...3])) ? nil : :date
end
# TESTS
def test_covers_worked_cases
  assert_kind "2150119901001", :length
  assert_kind "01501199010012", :structure
  assert_kind "23002199010012", :date
  assert_kind "12902200050011", nil
end

# ==== libya-al-raqm-al-watani
def validate_compact(s)
  # A national number is twelve digits.
  shape = check_digits(s, 12)
  return shape if shape
  # The first digit is the sex: 1 male, 2 female; anything else is Structure.
  return :structure unless %w[1 2].include?(s[0])

  # Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
  # check digit is not checked because its algorithm is not published.
  (1900..2099).cover?(field(s[1...5])) ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "11980001234", :length
  assert_kind "319800012345", :structure
  assert_kind "118800012345", :structure
  assert_kind "220050012345", nil
end

# ==== mocambique-numero-unico-de-identificacao-tributaria
def validate_compact(s)
  # A NUIT is nine digits.
  shape = check_digits(s, 9)
  return shape if shape

  d = digits_of(s)
  # The first eight digits weighted 8 9 4 5 6 7 8 9, modulo 11.
  remainder = weighted_sum(d, [8, 9, 4, 5, 6, 7, 8, 9]) % 11
  # A remainder of 10 is written as 1; otherwise the remainder is the check digit. The ninth
  # digit must equal it, else Checksum.
  check = remainder == 10 ? 1 : remainder
  check == d[8] ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "12345678", :length
  assert_kind "123456784", :checksum
  assert_kind "401626638", nil
  assert_kind "100000131", nil
  assert_kind "100000130", :checksum
end

# ==== mongol-registriin-dugaar
def validate_compact(s)
  # The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү
  # (АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ).
  letters = "\u0410\u0411\u0412\u0413\u0414\u0415\u0401\u0416\u0417\u0418\u0419\u041A" \
            "\u041B\u041C\u041D\u041E\u04E8\u041F\u0420\u0421\u0422\u0423\u04AE\u0424" \
            "\u0425\u0426\u0427\u0428\u0429\u042A\u042B\u042C\u042D\u042E\u042F"
  letter = ->(c) { letters.include?(c) }
  digit = ->(c) { c >= "0" && c <= "9" }
  # A Ruby String indexes characters (code points), as the Rust Vec of chars does.
  chars = s.chars
  # Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
  # fails too); anything else is Characters.
  return :characters if chars.empty? || !chars.all? { |c| digit.call(c) || letter.call(c) }
  # Two letters and eight digits: ten characters (not bytes), else Length.
  return :length if chars.length != 10
  # Characters 0-1 are letters and 2-9 digits; anything else is Structure.
  unless letter.call(chars[0]) && letter.call(chars[1]) && chars[2..].all? { |c| digit.call(c) }
    return :structure
  end

  # The eight digits, now ASCII, so positions are those of the Rust bytes.
  d = chars[2..].join
  # A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
  month = field(d[2...4])
  year = month > 20 ? 2000 + field(d[0...2]) : 1900 + field(d[0...2])
  month -= 20 if month > 20
  # The birth date must be a real day, else Date. The control digit is not checked.
  is_calendar_date(year, month, field(d[4...6])) ? nil : :date
end
# TESTS
def test_covers_worked_cases
  assert_kind "\u0423\u04119001011", :length
  assert_kind "\u0423190010112", :structure
  assert_kind "\u0423\u041190130112", :date
  assert_kind "\u04E8\u04AE02270934", nil
  assert_kind "\u0443\u043190010112", :characters
  assert_kind "UB90010112", :characters
end

# ==== pilipinas-philsys-card-number
def validate_compact(s)
  # Format only: sixteen digits. No check digit is applied because none is published.
  check_digits(s, 16)
end
# TESTS
def test_covers_worked_cases
  assert_kind "123456789012", :length
end

# ==== qatar-al-raqm-al-shakhsi
def validate_compact(s)
  # A QID is eleven digits.
  shape = check_digits(s, 11)
  return shape if shape

  # The first digit is the century of birth: 2 or 3; anything else is Structure.
  %w[2 3].include?(s[0]) ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "2856341234", :length
  assert_kind "18563412345", :structure
end

# ==== sakartvelo-piradi-nomeri
def validate_compact(s)
  # Format only: eleven digits. The check digit (position 2) is not checked because its
  # formula is not published.
  check_digits(s, 11)
end
# TESTS
def test_covers_worked_cases
  assert_kind "0100101234", :length
end

# ==== senegal-carte-d-identite-biometrique-cedeao
def validate_compact(s)
  # A card number is seventeen digits.
  shape = check_digits(s, 17)
  return shape if shape
  # The first digit is the sex: 1 male, 2 female; anything else is Structure.
  return :structure unless %w[1 2].include?(s[0])

  # Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
  is_calendar_date(field(s[3...7]), field(s[7...9]), field(s[9...11])) ? nil : :date
end
# TESTS
def test_covers_worked_cases
  assert_kind "1011980011512345", :length
  assert_kind "30119800115123456", :structure
  assert_kind "10119800230123456", :date
  assert_kind "21420000229000011", nil
end

# ==== senegal-numero-d-identification-national
def validate_compact(s)
  # Thirteen digits, or fourteen with the differentiation index.
  shape = check_digits(s, 13, 14)
  return shape if shape

  # The first digit is the sex: 1 male, 2 female; anything else is Structure.
  %w[1 2].include?(s[0]) ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "123419850123", :length
  assert_kind "3234198501234", :structure
  assert_kind "22341985012341", nil
end

# ==== uganda-national-identification-number
def validate_compact(s)
  # Only digits and upper-case letters may appear.
  return :characters unless is_upper_alnum(s)
  # A NIN is exactly fourteen characters.
  return :length if s.length != 14

  # Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
  # is Structure.
  is_upper(s[0...2]) && is_digits(s[2...10]) ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "CM90123456ABC", :length
  assert_kind "C190123456ABCD", :structure
  assert_kind "CM9012345AABCD", :structure
  assert_kind "CF85012345678X", nil
end

# ==== zambia-national-registration-card-number
def validate_compact(s)
  # A National Registration Card number is nine digits once the slashes are removed.
  shape = check_digits(s, 9)
  return shape if shape

  # The last digit is the citizenship category, 1 to 3; anything else is Structure.
  %w[1 2 3].include?(s[8]) ? nil : :structure
end
# TESTS
def test_covers_worked_cases
  assert_kind "12345678", :length
  assert_kind "123456/78/4", :structure
  assert_kind "479974/11/3", nil
end

# ==== zimbabwe-national-registration-number
def validate_compact(s)
  # The check letters in order of remainder, 0 to 22.
  letters = "ZABCDEFGHJKLMNPQRSTVWXY"
  # Only digits and upper-case letters may appear once separators are removed.
  return :characters unless is_upper_alnum(s)
  # Two office digits, six or seven serial digits, one letter and two district digits.
  return :length unless (11..12).cover?(s.length)

  n = s.length
  letter = s[n - 3]
  # Everything but the third-last character is digits and that character is a letter, else
  # Structure.
  return :structure unless is_digits(s[0...(n - 3)]) && is_upper(letter) && is_digits(s[(n - 2)..])

  # The office code and serial as one number, modulo 23, indexes the letter table; a
  # different letter is Checksum.
  letters[modulo(s[0...(n - 3)], 23)] == letter ? nil : :checksum
end
# TESTS
def test_covers_worked_cases
  assert_kind "63123456B7", :length
  assert_kind "63123456778", :structure
  assert_kind "63-123456C78", :checksum
  assert_kind "70-128273H70", nil
  assert_kind "70-1282730L70", nil
  assert_kind "08-123456S08", nil
end
