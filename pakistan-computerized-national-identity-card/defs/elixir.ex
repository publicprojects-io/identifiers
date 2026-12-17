# ==== pakistan-computerized-national-identity-card
defp validate_compact(s) do
  # Digits only (else Characters), thirteen of them (else Length).
  with :ok <- check_digits(s, [13]) do
    # Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
    # they are a Structure error. There is no check digit to apply.
    if :binary.at(s, 0) in ?1..?7, do: :ok, else: {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("352021234567", :length)
  expect("0520212345671", :structure)
end
