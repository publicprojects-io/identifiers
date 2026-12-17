# ==== nederland-burgerservice-nummer
defp validate_compact(s) do
  # Only digits (else Characters), exactly nine (else Length).
  with :ok <- check_digits(s, [9]) do
    # Signed digit values, because the last digit has a negative weight.
    d = digits_of(s)
    # The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
    # ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
    sum = d |> Enum.zip([9, 8, 7, 6, 5, 4, 3, 2, -1]) |> Enum.map(fn {a, w} -> a * w end) |> Enum.sum()
    # The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
    # issued. Either failure is Checksum.
    if rem(sum, 11) == 0 and sum != 0, do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "checks elfproef and rejects all zeros" do
  expect("111222333", :ok)
  expect("000000000", :checksum)
  expect("111222334", :checksum)
end
