# ==== prathet-thai-lek-prajam-tua-prachachon
defp validate_compact(s) do
  # A Thai national ID number is thirteen digits (the first gives the person's category).
  with :ok <- check_digits(s, [13]) do
    d = digits_of(s)
    # The first twelve digits are weighted 13 down to 2 from the left.
    sum = weighted_sum(d, [13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2])
    # The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
    # It must equal the thirteenth digit, else Checksum.
    if rem(11 - rem(sum, 11), 10) == Enum.at(d, 12), do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "covers worked cases" do
  expect("0101700203514", :checksum)
end
