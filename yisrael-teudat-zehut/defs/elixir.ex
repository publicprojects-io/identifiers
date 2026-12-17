# ==== yisrael-teudat-zehut
defp validate_compact(s) do
  # The full nine-digit form, including leading zeros, is required.
  with :ok <- check_digits(s, [9]) do
    # A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    total =
      digits_of(s)
      |> Enum.with_index()
      |> Enum.map(fn {v, i} ->
        # Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        product = v * if(rem(i, 2) == 0, do: 1, else: 2)
        # A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        if product > 9, do: product - 9, else: product
      end)
      |> Enum.sum()

    # The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    if rem(total, 10) == 0, do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "checks nine digits and luhn" do
  expect("000000018", :ok)
  expect("18", :length)
  expect("000000019", :checksum)
end
