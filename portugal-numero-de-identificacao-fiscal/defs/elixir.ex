# ==== portugal-numero-de-identificacao-fiscal
defp validate_compact(s) do
  # Only digits (else Characters), exactly nine (else Length).
  with :ok <- check_digits(s, [9]) do
    # Digit values: d[0..8] the number, d[8] the check digit.
    d = digits_of(s)
    # Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    # remainder modulo 11, so 1 to 11.
    check = 11 - rem(weighted_sum(d, [9, 8, 7, 6, 5, 4, 3, 2]), 11)
    # 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    # must match; otherwise Checksum.
    if (if check >= 10, do: 0, else: check) == Enum.at(d, 8) do
      :ok
    else
      {:error, :checksum}
    end
  end
end
# TESTS
test "checks ten and eleven map to zero" do
  expect("123456789", :ok)
  expect("200000080", :ok)
  expect("200000020", :ok)
  expect("123456780", :checksum)
end
