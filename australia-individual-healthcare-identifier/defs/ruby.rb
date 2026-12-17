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
