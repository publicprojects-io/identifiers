# ==== osterreich-sozialversicherungsnummer
defp validate_compact(s) do
  # Only digits (else Characters), exactly ten (else Length).
  with :ok <- check_digits(s, [10]) do
    # Digit values: d[0..3] serial, d[3] check digit, d[4..10] DDMMYY.
    d = digits_of(s)

    cond do
      # Serial numbers never start with 0 (Structure).
      hd(d) == 0 ->
        {:error, :structure}

      # Positions 7-8 are the month and 5-6 the day; the year in 9-10 has no century, so the
      # pair only needs to exist in some year, 29 February included (else Date).
      not is_month_day(field(binary_part(s, 6, 2)), field(binary_part(s, 4, 2))) ->
        {:error, :date}

      true ->
        # Weights 3 7 9 for the serial, 0 for the check digit itself (position 4), and
        # 5 8 4 2 1 6 for the date; the remainder modulo 11 is the check digit.
        remainder = rem(weighted_sum(d, [3, 7, 9, 0, 5, 8, 4, 2, 1, 6]), 11)
        # A remainder of 10 cannot be one digit, so such serials are skipped when issuing;
        # otherwise the fourth digit must match. Both failures are Checksum.
        if remainder != 10 and remainder == Enum.at(d, 3), do: :ok, else: {:error, :checksum}
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("0237010180", :structure)
end
