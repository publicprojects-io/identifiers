# ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
defp validate_compact(s) do
  # A personal identification number (PIN) is fourteen digits.
  with :ok <- check_digits(s, [14]) do
    cond do
      # The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
      # Structure.
      :binary.at(s, 0) not in [?1, ?2] ->
        {:error, :structure}

      # Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
      # digit is not checked because its algorithm is not published.
      is_calendar_date(
        field(binary_part(s, 5, 4)),
        field(binary_part(s, 3, 2)),
        field(binary_part(s, 1, 2))
      ) ->
        :ok

      true ->
        {:error, :date}
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("2150119901001", :length)
  expect("01501199010012", :structure)
  expect("23002199010012", :date)
  expect("12902200050011", :ok)
end
