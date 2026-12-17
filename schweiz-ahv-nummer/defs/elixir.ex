# ==== schweiz-ahv-nummer
defp validate_compact(s) do
  # Only digits (else Characters), exactly thirteen (else Length).
  with :ok <- check_digits(s, [13]) do
    # The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
    # Switzerland; any other prefix is not an AHV number (Structure).
    if not String.starts_with?(s, "756") do
      {:error, :structure}
    else
      # Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
      d = digits_of(s)
      # EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
      # ... (even index weight 1, odd index weight 3) and added up.
      sum =
        d
        |> Enum.take(12)
        |> Enum.with_index()
        |> Enum.map(fn {n, i} -> n * if(rem(i, 2) == 0, do: 1, else: 3) end)
        |> Enum.sum()

      # The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
      # a mismatch with the thirteenth digit is Checksum.
      if rem(10 - rem(sum, 10), 10) == Enum.at(d, 12), do: :ok, else: {:error, :checksum}
    end
  end
end
# TESTS
test "checks country prefix and ean13" do
  expect("756.9217.0706.00", :ok)
  expect("755.9217.0769.85", :structure)
  expect("756.9217.0769.84", :checksum)
end
