# ==== indonesia-nomor-induk-kependudukan
defp validate_compact(s) do
  # A NIK is sixteen digits.
  with :ok <- check_digits(s, [16]) do
    # Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    # No province is numbered 00, so that start is Structure.
    if String.starts_with?(s, "00") do
      {:error, :structure}
    else
      # Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
      day = field(binary_part(s, 6, 2))
      day = if day > 40, do: day - 40, else: day
      # Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
      # must be possible in some year, else Date.
      if is_month_day(field(binary_part(s, 8, 2)), day), do: :ok, else: {:error, :date}
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("0071014501800001", :structure)
end
