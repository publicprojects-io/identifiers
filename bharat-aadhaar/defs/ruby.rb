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
