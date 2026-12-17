# ==== south-africa-identity-number
defp validate_compact(s) do
  # A South African ID number is thirteen digits.
  with :ok <- check_digits(s, [13]) do
    cond do
      # Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
      # is not encoded, so 29 February is allowed in any year; an impossible day is Date.
      not is_month_day(field(binary_part(s, 2, 2)), field(binary_part(s, 4, 2))) ->
        {:error, :date}

      # Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
      # Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
      :binary.at(s, 10) not in [?0, ?1] ->
        {:error, :structure}

      # Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
      # check over the whole number; failure is Checksum.
      luhn_valid(s) ->
        :ok

      true ->
        {:error, :checksum}
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("8001015009287", :structure)
end
