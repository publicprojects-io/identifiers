# ==== qatar-al-raqm-al-shakhsi
defp validate_compact(s) do
  # A QID is eleven digits.
  with :ok <- check_digits(s, [11]) do
    # The first digit is the century of birth: 2 or 3; anything else is Structure.
    if :binary.at(s, 0) in [?2, ?3], do: :ok, else: {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("2856341234", :length)
  expect("18563412345", :structure)
end
