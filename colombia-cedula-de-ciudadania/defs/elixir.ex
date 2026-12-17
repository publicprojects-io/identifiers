# ==== colombia-cedula-de-ciudadania
defp validate_compact(s) do
  # Format only: 6 to 10 digits once the dots are removed. There is no check digit.
  check_digits(s, [6, 7, 8, 9, 10])
end
# TESTS
test "covers worked cases" do
  expect("10203040500", :length)
end
