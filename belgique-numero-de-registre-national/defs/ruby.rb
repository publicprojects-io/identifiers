# ==== belgique-numero-de-registre-national
def validate_compact(s)
  # Only digits (else Characters), exactly eleven (else Length).
  shape = check_digits(s, 11)
  return shape if shape

  # Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
  month = field(s[2...4])
  day = field(s[4...6])
  # Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
  # people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
  # month, giving 20-32 or 40-52. Any other month value is a Date error.
  return :date if month > 12 && !(20..32).cover?(month) && !(40..52).cover?(month)
  # The day may be 00 (unknown) but never above 31. The month/day pair is not checked
  # against a calendar because of these placeholder values.
  return :date if day > 31
  # Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
  # which is a Structure error rather than a date or checksum problem.
  return :structure if field(s[6...9]).zero?

  # Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
  check = number(s[9..])
  base = number(s[0...9])
  # The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
  expected = ->(n) { 97 - (n % 97) }
  # For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
  # is the same as adding 2,000,000,000. The century is not written anywhere else, so the
  # number is valid if either form matches; neither matching is a Checksum error.
  if check == expected.call(base) || check == expected.call(2_000_000_000 + base)
    nil
  else
    :checksum
  end
end
# TESTS
def test_covers_worked_cases
  assert_kind "20.01.01-001.37", nil
end

def test_checks_century_bis_months_and_serial
  assert_kind "00.01.01-001.05", nil
  assert_kind "85.27.30-033.71", nil
  assert_kind "85.47.30-033.17", nil
  assert_kind "85.00.00-001.38", nil
  assert_kind "85.13.01-001.00", :date
  assert_kind "85.07.30-000.61", :structure
  assert_kind "85.07.30-033.29", :checksum
end
