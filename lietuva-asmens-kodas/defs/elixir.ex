# ==== lietuva-asmens-kodas
defp validate_compact(s) do
  # Only digits (else Characters), exactly eleven (else Length).
  with :ok <- check_digits(s, [11]) do
    # Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    d = digits_of(s)
    first = hd(d)

    cond do
      # The first digit is 1-6 (odd men, even women); 0, 7, 8 and 9 are not used (Structure).
      first not in 1..6 ->
        {:error, :structure}

      # 1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s: (d - 1) / 2 is 0, 1 or 2.
      # Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
      not is_calendar_date(
        1800 + div(first - 1, 2) * 100 + field(binary_part(s, 1, 2)),
        field(binary_part(s, 3, 2)),
        field(binary_part(s, 5, 2))
      ) ->
        {:error, :date}

      true ->
        # First pass: weights 1 to 9 then 1 over the first ten digits, modulo 11.
        check = rem(weighted_sum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 1]), 11)

        # A remainder of 10 is not a single digit, so a second pass uses weights shifted by two.
        check =
          if check == 10 do
            second = rem(weighted_sum(d, [3, 4, 5, 6, 7, 8, 9, 1, 2, 3]), 11)
            # If that is 10 as well, the check digit is 0.
            if second == 10, do: 0, else: second
          else
            check
          end

        # The eleventh digit must match; otherwise Checksum.
        if check == Enum.at(d, 10), do: :ok, else: {:error, :checksum}
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("03309240064", :structure)
  expect("33319240064", :date)
  expect("13309240064", :checksum)
end
