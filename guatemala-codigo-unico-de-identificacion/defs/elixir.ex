# ==== guatemala-codigo-unico-de-identificacion
defp validate_compact(s) do
  # Number of municipalities in each of the 22 departments, indexed by department code
  # minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
  municipalities = [17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17]
  # Digits only (else Characters), thirteen of them (else Length).
  with :ok <- check_digits(s, [13]) do
    # Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    # (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    department = field(binary_part(s, 9, 2))
    municipality = field(binary_part(s, 11, 2))
    # Look up the municipality count for the department; department 00 underflows and codes
    # above 22 fall off the table, both reported as Structure.
    count = if department in 1..22, do: Enum.at(municipalities, department - 1), else: nil

    cond do
      count == nil -> {:error, :structure}
      # The municipality must be 01 up to that department's count, else Structure.
      municipality in 1..count -> :ok
      true -> {:error, :structure}
    end
  end
end
# TESTS
test "checks department and municipality" do
  # Department 23 does not exist.
  expect("2643138602301", :structure)
  # Department 01 has only 17 municipalities, so 18 is out of range.
  expect("2643138600118", :structure)
  # Municipality 17, the last one in department 01, is accepted.
  expect("2643138600117", :ok)
end

test "covers worked cases" do
  expect("264313860010", :length)
end
