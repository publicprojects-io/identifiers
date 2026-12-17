# ==== guatemala-codigo-unico-de-identificacion
def validate_compact(s)
  # Number of municipalities in each of the 22 departments, indexed by department code
  # minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
  municipalities = [
    17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17
  ]
  # Digits only (else Characters), thirteen of them (else Length).
  shape = check_digits(s, 13)
  return shape if shape

  # Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
  # (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
  department = field(s[9...11])
  municipality = field(s[11...13])
  # Look up the municipality count for the department; department 00 underflows and codes
  # above 22 fall off the table, both reported as Structure.
  return :structure if department < 1 || department > municipalities.length

  count = municipalities[department - 1]
  # The municipality must be 01 up to that department's count, else Structure.
  (1..count).cover?(municipality) ? nil : :structure
end
# TESTS
def test_checks_department_and_municipality
  # Department 23 does not exist.
  assert_kind "2643138602301", :structure
  # Department 01 has only 17 municipalities, so 18 is out of range.
  assert_kind "2643138600118", :structure
  # Municipality 17, the last one in department 01, is accepted.
  assert_kind "2643138600117", nil
end

def test_covers_worked_cases
  assert_kind "264313860010", :length
end
