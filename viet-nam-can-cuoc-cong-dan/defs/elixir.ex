# ==== viet-nam-can-cuoc-cong-dan
defp validate_compact(s) do
  # Format only: twelve digits. No check digit is applied because none is published.
  check_digits(s, [12])
end
# TESTS
test "covers worked cases" do
  expect("00108012345", :length)
end
