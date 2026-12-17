# ==== sakartvelo-piradi-nomeri
def validate_compact(s)
  # Format only: eleven digits. The check digit (position 2) is not checked because its
  # formula is not published.
  check_digits(s, 11)
end
# TESTS
def test_covers_worked_cases
  assert_kind "0100101234", :length
end
