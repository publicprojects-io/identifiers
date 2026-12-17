# ==== lietuva-pasas
defp validate_compact(s) do
  # Format only: eight digits. No check digit is applied because none is published.
  check_digits(s, [8])
end
# TESTS
test "covers worked cases" do
  expect("1234567", :length)
end
