# ==== luxembourg-matricule
def validate_compact(s)
  # Only digits (else Characters), exactly thirteen (else Length).
  shape = check_digits(s, 13)
  return shape if shape
  # Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
  # date must exist (else Date).
  return :date unless is_calendar_date(field(s[0...4]), field(s[4...6]), field(s[6...8]))

  # Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
  # together must pass the Luhn test.
  luhn = luhn_valid(s[0...12])
  # Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
  # digit), so it is tested on those eleven followed by the last digit.
  verhoeff = verhoeff_valid(s[0...11] + s[12..])
  # Both check digits must hold; either failing is Checksum.
  luhn && verhoeff ? nil : :checksum
end
# TESTS
def test_rejects_each_check_digit
  # The example with its Luhn digit (position 12) changed from 3 to 4.
  assert_kind "1893120105742", :checksum
  # The example with its Verhoeff digit (position 13) changed from 2 to 3.
  assert_kind "1893120105733", :checksum
  # Month 13 does not exist, so the date rule fires before either check digit.
  assert_kind "1893130105732", :date
end

def test_covers_worked_cases
  assert_kind "189312010573", :length
end
