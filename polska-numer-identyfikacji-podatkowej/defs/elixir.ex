# ==== polska-numer-identyfikacji-podatkowej
defp validate_compact(s) do
  # Only digits (else Characters), exactly ten (else Length).
  with :ok <- check_digits(s, [10]) do
    # Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
    d = digits_of(s)
    # The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
    remainder = rem(weighted_sum(d, [6, 5, 7, 2, 3, 4, 5, 6, 7]), 11)
    # The remainder is the check digit; 10 cannot be one digit, so such numbers are never
    # issued. A mismatch or a 10 is Checksum.
    if remainder != 10 and remainder == Enum.at(d, 9), do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "covers worked cases" do
  expect("0234563218", :checksum)
end
