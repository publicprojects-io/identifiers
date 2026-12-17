# ==== senegal-carte-d-identite-biometrique-cedeao
defp validate_compact(s) do
  # A card number is seventeen digits.
  with :ok <- check_digits(s, [17]) do
    cond do
      # The first digit is the sex: 1 male, 2 female; anything else is Structure.
      :binary.at(s, 0) not in [?1, ?2] ->
        {:error, :structure}

      # Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
      is_calendar_date(
        field(binary_part(s, 3, 4)),
        field(binary_part(s, 7, 2)),
        field(binary_part(s, 9, 2))
      ) ->
        :ok

      true ->
        {:error, :date}
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("1011980011512345", :length)
  expect("30119800115123456", :structure)
  expect("10119800230123456", :date)
  expect("21420000229000011", :ok)
end
