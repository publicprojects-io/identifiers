# ==== sakartvelo-piradi-nomeri
defp validate_compact(s) do
  # Format only: eleven digits. The check digit (position 2) is not checked because its
  # formula is not published.
  check_digits(s, [11])
end
# TESTS
test "covers worked cases" do
  expect("0100101234", :length)
end
