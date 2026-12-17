# ==== slovensko-rodne-cislo
defp validate_compact(s) do
  # Only digits (else Characters); nine (old format) or ten (with check digit), else Length.
  with :ok <- check_digits(s, [9, 10]) do
    # Positions 1-2 are the year, 3-4 the month (with offsets), 5-6 the day.
    yy = field(binary_part(s, 0, 2))
    month = field(binary_part(s, 2, 2))
    day = field(binary_part(s, 4, 2))

    # The nine-digit form was only issued before 1954; a nine-digit number with a year of
    # 54 or above is not a shape that exists (Structure).
    if byte_size(s) == 9 and yy >= 54 do
      {:error, :structure}
    else
      # Women have 50 added to the month; remove it.
      month = if month > 50, do: month - 50, else: month
      # Since 2004, 20 more is added when all serial numbers for a birth date are used up;
      # remove that too (a woman's month can thus be 71-82).
      month = if month > 20, do: month - 20, else: month
      # Ten-digit numbers started in 1954, so a ten-digit number with a year below 54 is from
      # the 2000s; everything else is from the 1900s.
      year = if byte_size(s) == 10 and yy < 54, do: 2000 + yy, else: 1900 + yy

      cond do
        # The full date must exist in that year (else Date).
        not is_calendar_date(year, month, day) ->
          {:error, :date}

        # The old nine-digit numbers have no check digit, so a valid date is all there is.
        byte_size(s) == 9 ->
          :ok

        true ->
          # Positions 1-9 and the check digit in position 10.
          first9 = number(binary_part(s, 0, 9))
          check = number(binary_part(s, 9, 1))

          # The check digit makes the whole ten-digit number divisible by 11. When the first nine
          # modulo 11 gave 10, no digit could do that, and until 1985 such numbers were issued
          # with a check of 0 instead. Neither case holding is a Checksum error.
          if rem(number(s), 11) == 0 or (rem(first9, 11) == 10 and check == 0) do
            :ok
          else
            {:error, :checksum}
          end
      end
    end
  end
end
# TESTS
test "checks nine digit overflow month and mod11" do
  expect("530101/123", :ok)
  expect("540101/123", :structure)
  expect("047101/0012", :ok)
  expect("800101/0040", :ok)
  expect("010229/0016", :date)
  expect("736028/5164", :checksum)
end
