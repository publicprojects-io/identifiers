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
