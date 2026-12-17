# ==== pilipinas-philsys-card-number
defp validate_compact(s) do
  # Format only: sixteen digits. No check digit is applied because none is published.
  check_digits(s, [16])
end
# TESTS
test "covers worked cases" do
  expect("123456789012", :length)
end
