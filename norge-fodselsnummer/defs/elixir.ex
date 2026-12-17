# ==== norge-fodselsnummer
defp validate_compact(s) do
  # Only digits (else Characters), exactly eleven (else Length).
  with :ok <- check_digits(s, [11]) do
    # Digit values: d[0..6] date, d[6..9] individual number, d[9] and d[10] check digits.
    d = digits_of(s)
    # Positions 1-2 are the day and 3-4 the month of birth.
    day = field(binary_part(s, 0, 2))
    month = field(binary_part(s, 2, 2))
    # A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
    # to the day; remove it to get the real day.
    day = if day > 40, do: day - 40, else: day
    # An H-number (a temporary health-care number) adds 40 to the month in the same way.
    month = if month > 40, do: month - 40, else: month
    # Positions 5-6 are the year within the century.
    yy = field(binary_part(s, 4, 2))
    # Positions 7-9 are the individual number; its range, together with the year, fixes the
    # century of birth.
    serial = field(binary_part(s, 6, 3))
    # Allocation rules:
    #   000-499 -> 1900-1999
    #   500-749 with year 54-99 -> 1854-1899
    #   900-999 with year 40-99 -> 1940-1999
    #   500-999 with year 00-39 -> 2000-2039
    # Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
    # birth year cannot be determined and the number is reported as Date.
    century =
      cond do
        serial < 500 -> 1900
        serial < 750 and yy >= 54 -> 1800
        serial >= 900 and yy >= 40 -> 1900
        yy < 40 -> 2000
        true -> nil
      end

    cond do
      century == nil ->
        {:error, :date}

      # The resulting full date must exist, leap years included (else Date).
      not is_calendar_date(century + yy, month, day) ->
        {:error, :date}

      true ->
        # Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is
        # written as 0. A result of 10 is kept as 10 so it can be rejected below.
        k = fn weights ->
          case 11 - rem(weighted_sum(d, weights), 11) do
            11 -> 0
            n -> n
          end
        end

        # The first check digit (position 10) covers the nine date and individual digits.
        k1 = k.([3, 7, 6, 1, 8, 9, 4, 5, 2])
        # The second check digit (position 11) covers those nine plus the first check digit.
        k2 = k.([5, 4, 3, 2, 7, 6, 5, 4, 3, 2])

        # Both must match their positions, and neither may be 10, because individual numbers
        # that would produce a two-digit check are skipped when numbers are issued (Checksum).
        if k1 == Enum.at(d, 9) and k2 == Enum.at(d, 10) and k1 != 10 and k2 != 10 do
          :ok
        else
          {:error, :checksum}
        end
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("81010750160", :date)
  expect("11010750160", :checksum)
end
