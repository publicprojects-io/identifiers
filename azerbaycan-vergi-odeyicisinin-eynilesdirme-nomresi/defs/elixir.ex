# ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
defp validate_compact(s) do
  # A VOEN is ten digits.
  with :ok <- check_digits(s, [10]) do
    # The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    # The ninth digit is not checked because its algorithm is not published.
    if :binary.at(s, 9) in [?1, ?2], do: :ok, else: {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("140005742", :length)
  expect("1400057423", :structure)
  expect("1525855852", :ok)
end
