# ==== magyarorszag-taj-szam
defp validate_compact(s) do
  # Only digits (else Characters), exactly nine (else Length).
  with :ok <- check_digits(s, [9]) do
    # Digit values: d[0..8] the serial, d[8] the check digit.
    d = digits_of(s)

    # Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
    # must equal the ninth digit, otherwise Checksum.
    if rem(weighted_sum(d, [3, 7, 3, 7, 3, 7, 3, 7]), 10) == Enum.at(d, 8) do
      :ok
    else
      {:error, :checksum}
    end
  end
end
# TESTS
test "checks alternating three seven weights" do
  expect("111 111 110", :ok)
  expect("123 456 788", :ok)
  expect("111 111 111", :checksum)
end
