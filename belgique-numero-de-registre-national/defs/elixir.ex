# ==== belgique-numero-de-registre-national
defp validate_compact(s) do
  # Only digits (else Characters), exactly eleven (else Length).
  with :ok <- check_digits(s, [11]) do
    # Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
    month = field(binary_part(s, 2, 2))
    day = field(binary_part(s, 4, 2))

    cond do
      # Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
      # people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
      # month, giving 20-32 or 40-52. Any other month value is a Date error.
      month > 12 and month not in 20..32 and month not in 40..52 ->
        {:error, :date}

      # The day may be 00 (unknown) but never above 31. The month/day pair is not checked
      # against a calendar because of these placeholder values.
      day > 31 ->
        {:error, :date}

      # Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
      # which is a Structure error rather than a date or checksum problem.
      field(binary_part(s, 6, 3)) == 0 ->
        {:error, :structure}

      true ->
        # Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
        check = number(binary_part(s, 9, 2))
        base = number(binary_part(s, 0, 9))
        # The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
        expected = fn n -> 97 - rem(n, 97) end
        # For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
        # is the same as adding 2,000,000,000. The century is not written anywhere else, so the
        # number is valid if either form matches; neither matching is a Checksum error.
        if check == expected.(base) or check == expected.(2_000_000_000 + base) do
          :ok
        else
          {:error, :checksum}
        end
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("20.01.01-001.37", :ok)
end

test "checks century bis months and serial" do
  expect("00.01.01-001.05", :ok)
  expect("85.27.30-033.71", :ok)
  expect("85.47.30-033.17", :ok)
  expect("85.00.00-001.38", :ok)
  expect("85.13.01-001.00", :date)
  expect("85.07.30-000.61", :structure)
  expect("85.07.30-033.29", :checksum)
end
