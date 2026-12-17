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
