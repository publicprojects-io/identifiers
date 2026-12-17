# ==== iran-kod-e-melli
defp validate_compact(s) do
  # A national code is ten digits (the first three identify the issuing office).
  with :ok <- check_digits(s, [10]) do
    first = :binary.at(s, 0)
    # Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    # common placeholder input, so ten identical digits are rejected as Structure.
    if Enum.all?(:binary.bin_to_list(s), &(&1 == first)) do
      {:error, :structure}
    else
      d = digits_of(s)
      # The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
      remainder = rem(weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]), 11)
      # A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
      check = if remainder < 2, do: remainder, else: 11 - remainder
      # The tenth digit must equal the computed check, else Checksum.
      if check == Enum.at(d, 9), do: :ok, else: {:error, :checksum}
    end
  end
end
# TESTS
test "checks repeated digits and low remainders" do
  expect("0499370899", :ok)
  expect("0499370090", :ok)
  expect("0499370041", :ok)
  expect("1111111111", :structure)
  expect("0499370890", :checksum)
end
