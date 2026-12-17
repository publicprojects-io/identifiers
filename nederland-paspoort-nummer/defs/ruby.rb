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
