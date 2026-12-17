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
