# ==== bharat-ayushman-bharat-health-account-number
defp validate_compact(s) do
  # Format only: fourteen digits. No check digit is applied because none is published.
  check_digits(s, [14])
end
# TESTS
test "covers worked cases" do
  expect("1234567890123", :length)
end
