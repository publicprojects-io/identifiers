# ==== latvija-personas-kods
defp validate_compact(s) do
  # Only digits (else Characters), exactly eleven (else Length).
  with :ok <- check_digits(s, [11]) do
    # New-style codes start with 32 and are otherwise random: no date and no check digit,
    # so nothing more can be verified.
    if String.starts_with?(s, "32") do
      :ok
    else
      # Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
      d = digits_of(s)

      cond do
        # Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
        Enum.at(d, 6) > 2 ->
          {:error, :structure}

        # 0 is the 1800s, 1 the 1900s, 2 the 2000s.
        # Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
        not is_calendar_date(
          1800 + Enum.at(d, 6) * 100 + field(binary_part(s, 4, 2)),
          field(binary_part(s, 2, 2)),
          field(binary_part(s, 0, 2))
        ) ->
          {:error, :date}

        true ->
          # Weighted sum of the first ten digits (date, century digit and serial) with the fixed
          # weights 1 6 3 7 9 10 5 8 4 2; signed because it is subtracted next.
          sum = weighted_sum(d, [1, 6, 3, 7, 9, 10, 5, 8, 4, 2])
          # The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
          # The sum is at most 9 * 55 = 495, so 1101 - sum is positive; rem_euclid is just safe.
          check = rem(Integer.mod(1101 - sum, 11), 10)
          # The eleventh digit must match; otherwise Checksum.
          if check == Enum.at(d, 10), do: :ok, else: {:error, :checksum}
      end
    end
  end
end
# TESTS
test "checks modern prefix and legacy century" do
  expect("32009999999", :ok)
  expect("290200-20017", :ok)
  expect("290200-00017", :date)
  expect("161175-39997", :structure)
  expect("161175-19998", :checksum)
end
