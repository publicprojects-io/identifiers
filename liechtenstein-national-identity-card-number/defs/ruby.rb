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
