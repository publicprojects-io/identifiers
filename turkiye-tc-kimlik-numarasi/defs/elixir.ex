# ==== turkiye-tc-kimlik-numarasi
defp validate_compact(s) do
  # Only digits (else Characters), exactly eleven (else Length).
  with :ok <- check_digits(s, [11]) do
    # Numbers are never issued with a leading zero (Structure).
    if String.starts_with?(s, "0") do
      {:error, :structure}
    else
      # Signed digit values, because the first check subtracts and can go negative.
      d = List.to_tuple(digits_of(s))
      # Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
      odd = elem(d, 0) + elem(d, 2) + elem(d, 4) + elem(d, 6) + elem(d, 8)
      # Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
      even = elem(d, 1) + elem(d, 3) + elem(d, 5) + elem(d, 7)

      cond do
        # First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
        # rem_euclid keeps the result in 0..10 even when the difference is negative.
        Integer.mod(odd * 7 - even, 10) != elem(d, 9) ->
          {:error, :checksum}

        # Second check digit (position 11): the last digit of the sum of the first ten digits.
        rem(Enum.sum(Enum.take(Tuple.to_list(d), 10)), 10) == elem(d, 10) ->
          :ok

        true ->
          {:error, :checksum}
      end
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("00000000146", :structure)
  expect("20000000146", :checksum)
end
