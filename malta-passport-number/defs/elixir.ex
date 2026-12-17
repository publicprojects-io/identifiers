# ==== malta-passport-number
defp validate_compact(s) do
  # Format only: seven digits. No check digit is applied because none is published.
  check_digits(s, [7])
end
# TESTS
test "covers worked cases" do
  expect("123456", :length)
end
