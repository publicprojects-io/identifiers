# ==== eire-individual-health-identifier
defp validate_compact(s) do
  # Format only: ten digits. No check digit is applied because the HSE publishes none.
  check_digits(s, [10])
end
# TESTS
test "covers worked cases" do
  expect("123456789", :length)
end
