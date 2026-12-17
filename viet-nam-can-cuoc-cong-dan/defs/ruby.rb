# ==== viet-nam-can-cuoc-cong-dan
def validate_compact(s)
  # Format only: twelve digits. No check digit is applied because none is published.
  check_digits(s, 12)
end
# TESTS
def test_covers_worked_cases
  assert_kind "00108012345", :length
end
