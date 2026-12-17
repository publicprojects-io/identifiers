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
