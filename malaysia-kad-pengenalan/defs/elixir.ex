# ==== malaysia-kad-pengenalan
defp validate_compact(s) do
  # A MyKad number is twelve digits.
  with :ok <- check_digits(s, [12]) do
    # Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    # February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    # digit odd for men) are not checked. An impossible date is Date.
    if is_month_day(field(binary_part(s, 2, 2)), field(binary_part(s, 4, 2))),
      do: :ok,
      else: {:error, :date}
  end
end
# TESTS
test "checks month day and leap day" do
  expect("800101-14-5678", :ok)
  expect("990229-14-5678", :ok)
  expect("800230-14-5678", :date)
end
