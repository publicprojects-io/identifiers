# ==== ellada-dematerialised-securities-system
defp validate_compact(s) do
  # Format only: ten digits. No check digit is applied because none is published.
  check_digits(s, [10])
end
# TESTS
test "covers worked cases" do
  expect("123456789", :length)
end
