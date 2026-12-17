# ==== espana-tarjeta-sanitaria-individual
defp validate_compact(s) do
  cond do
    # Regional layouts differ, so only the character set is common: digits and upper-case
    # letters, else a Characters error.
    not is_upper_alnum(s) -> {:error, :characters}
    # Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    # digit is applied because no common one is published.
    byte_size(s) in 8..16 -> :ok
    true -> {:error, :length}
  end
end
# TESTS
test "covers worked cases" do
  expect("00000000000000000000", :length)
end
