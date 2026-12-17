# ==== al-kuwayt-al-raqm-al-madani
defp validate_compact(s) do
  # A Civil ID number is twelve digits.
  with :ok <- check_digits(s, [12]) do
    d = digits_of(s)
    first = Enum.at(d, 0)

    cond do
      # The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
      # is a Structure error.
      first not in 2..3 ->
        {:error, :structure}

      # Map 2 to 1900 and 3 to 2000.
      # Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
      not is_calendar_date(
        1700 + first * 100 + field(binary_part(s, 1, 2)),
        field(binary_part(s, 3, 2)),
        field(binary_part(s, 5, 2))
      ) ->
        {:error, :date}

      true ->
        # The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
        check = 11 - rem(weighted_sum(d, [2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]), 11)
        # A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
        # digit must equal it. Either failure is Checksum.
        if check < 10 and check == Enum.at(d, 11), do: :ok, else: {:error, :checksum}
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("29001150123", :length)
  expect("190011501239", :structure)
  expect("290013501239", :date)
  expect("290011501238", :checksum)
  expect("290011501247", :ok)
  expect("000000000027", :structure)
end
