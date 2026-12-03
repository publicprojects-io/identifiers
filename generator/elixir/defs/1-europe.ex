# ==== nhs-number
defp validate_compact(s) do
  # Only digits are allowed (else Characters), and exactly ten of them (else Length).
  with :ok <- check_digits(s, [10]) do
    # Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
    d = digits_of(s)
    # Multiply digits 1 to 9 by 10, 9, ..., 2 (the leftmost digit carries the highest weight)
    # and keep the remainder modulo 11; the tenth digit is not weighted.
    remainder = rem(weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]), 11)
    # The check digit is 11 minus the remainder, except that 11 (remainder 0) is written as 0.
    check = if remainder == 0, do: 0, else: 11 - remainder
    # A check of 10 cannot be written as one digit, so such numbers are never issued; any
    # other mismatch with the tenth digit is a typing error. Both report Checksum.
    if check == 10 or check != Enum.at(d, 9) do
      {:error, :checksum}
    else
      # All rules passed.
      :ok
    end
  end
end
# TESTS
test "checks modulus11 and unissued ten" do
  expect("9434765080", :ok)
  expect("9434765030", :checksum)
  expect("9434765918", :checksum)
end

# ==== alba-community-health-index
defp validate_compact(s) do
  # Only digits (else Characters), exactly ten of them (else Length).
  with :ok <- check_digits(s, [10]) do
    # Positions 1-2 are the day and 3-4 the month of birth. The two-digit year in 5-6 has no
    # century, so only a month/day pair that exists in some year (29 February included) is
    # required; anything else is reported as Date.
    if not is_month_day(field(binary_part(s, 2, 2)), field(binary_part(s, 0, 2))) do
      {:error, :date}
    else
      # Digit values: d[0..6] date, d[6..8] serial, d[8] sex (odd male, even female), d[9] check.
      d = digits_of(s)
      # Same Modulus-11 scheme as the NHS number: weights 10 down to 2 over the first nine.
      remainder = rem(weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]), 11)
      # 11 minus the remainder, with 11 written as 0.
      check = if remainder == 0, do: 0, else: 11 - remainder
      # A check of 10 is never issued; otherwise the tenth digit must match. Both are Checksum.
      if check == 10 or check != Enum.at(d, 9) do
        {:error, :checksum}
      else
        # Date and check digit are both valid.
        :ok
      end
    end
  end
end
# TESTS
test "rejects wrong check and bad date" do
  # The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
  expect("0101801239", :checksum)
  # Day 32 does not exist in any month, so the date rule fires before the checksum.
  expect("3201801238", :date)
  # Nine digits is one short of the required ten.
  expect("010101001", :length)
end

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

# ==== sverige-personnummer
defp validate_compact(s) do
  # Only digits (else Characters), ten or twelve of them (else Length).
  with :ok <- check_digits(s, [10, 12]) do
    # The twelve-digit form only adds the two century digits in front, so dropping them gives
    # the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
    ten = if byte_size(s) == 12, do: binary_part(s, 2, 10), else: s
    # In the ten-digit form, positions 3-4 are the month and 5-6 the day.
    mm = field(binary_part(ten, 2, 2))
    dd = field(binary_part(ten, 4, 2))
    # A samordningsnummer (coordination number, for people not registered as residents)
    # adds 60 to the day of birth; subtract it to recover the real day.
    dd = if dd > 60, do: dd - 60, else: dd
    # With a four-digit year the full calendar date can be checked, leap years included.
    # With only YY the century is unknown, so just the month and day ranges are checked.
    date_ok =
      if byte_size(s) == 12 do
        is_calendar_date(field(binary_part(s, 0, 4)), mm, dd)
      else
        mm in 1..12 and dd in 1..31
      end

    cond do
      # An impossible date is reported as Date.
      not date_ok -> {:error, :date}
      # The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
      # ten digits; the century digits of the long form are not part of it.
      luhn_valid(ten) -> :ok
      true -> {:error, :checksum}
    end
  end
end

defp compact_unchecked(value) do
  # Remove the usual separators, and also "+", which in the printed form replaces "-" for
  # people aged 100 or more and so carries no information the digits need.
  :binary.replace(strip_separators(value), "+", "", [:global])
end
# TESTS
test "checks plus coordination and leap years" do
  expect("811218+9876", :ok)
  expect("811278-9873", :ok)
  expect("20000229-2399", :ok)
  expect("19000229-2399", :date)
  expect("19811218-9877", :checksum)
end

# ==== polska-pesel
defp validate_compact(s) do
  # Only digits (else Characters), exactly eleven (else Length).
  with :ok <- check_digits(s, [11]) do
    # Digit values: d[0..6] date, d[6..10] serial (d[9] even for women), d[10] check digit.
    d = digits_of(s)
    # Positions 1-2 are the year within the century.
    yy = field(binary_part(s, 0, 2))
    # Positions 3-4 are the month plus a century offset (01-12, 21-32, 41-52, 61-72, 81-92).
    month_field = field(binary_part(s, 2, 2))
    # Positions 5-6 are the day.
    dd = field(binary_part(s, 4, 2))
    # Each block of twenty month values belongs to one century: +0 for the 1900s, +20 for the
    # 2000s, +40 for the 2100s, +60 for the 2200s, +80 for the 1800s. 100 and above cannot
    # encode any century, so it is a Date error.
    century =
      case div(month_field, 20) do
        0 -> 1900
        1 -> 2000
        2 -> 2100
        3 -> 2200
        4 -> 1800
        _ -> nil
      end

    cond do
      century == nil ->
        {:error, :date}

      # With the century known, the real month is the remainder and the full date must exist
      # (leap years included); otherwise Date.
      not is_calendar_date(century + yy, rem(month_field, 20), dd) ->
        {:error, :date}

      true ->
        # Weights 1 3 7 9 repeat over the first ten digits. The check digit is what brings the
        # weighted sum up to a multiple of 10: 10 minus the last digit of the sum, with 10 -> 0.
        check = rem(10 - rem(weighted_sum(d, [1, 3, 7, 9, 1, 3, 7, 9, 1, 3]), 10), 10)
        # The eleventh digit must equal it; otherwise Checksum.
        if check == Enum.at(d, 10), do: :ok, else: {:error, :checksum}
    end
  end
end
# TESTS
test "checks century offsets and leap years" do
  expect("99810100006", :ok)
  expect("00222900009", :ok)
  expect("00610100006", :ok)
  expect("00422900009", :date)
  expect("44051401358", :checksum)
end

# ==== schweiz-ahv-nummer
defp validate_compact(s) do
  # Only digits (else Characters), exactly thirteen (else Length).
  with :ok <- check_digits(s, [13]) do
    # The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
    # Switzerland; any other prefix is not an AHV number (Structure).
    if not String.starts_with?(s, "756") do
      {:error, :structure}
    else
      # Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
      d = digits_of(s)
      # EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
      # ... (even index weight 1, odd index weight 3) and added up.
      sum =
        d
        |> Enum.take(12)
        |> Enum.with_index()
        |> Enum.map(fn {n, i} -> n * if(rem(i, 2) == 0, do: 1, else: 3) end)
        |> Enum.sum()

      # The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
      # a mismatch with the thirteenth digit is Checksum.
      if rem(10 - rem(sum, 10), 10) == Enum.at(d, 12), do: :ok, else: {:error, :checksum}
    end
  end
end
# TESTS
test "checks country prefix and ean13" do
  expect("756.9217.0706.00", :ok)
  expect("755.9217.0769.85", :structure)
  expect("756.9217.0769.84", :checksum)
end

# ==== france-numero-d-identification-au-repertoire
defp validate_compact(s) do
  cond do
    # The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    # including lower case, or an empty string, is a Characters error.
    s == "" or not Enum.all?(:binary.bin_to_list(s), &(&1 in ?0..?9 or &1 == ?A or &1 == ?B)) ->
      {:error, :characters}

    # Thirteen-character body plus a two-digit key.
    byte_size(s) != 15 ->
      {:error, :length}

    true ->
      # Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
      # 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
      # may hold a letter.
      department = binary_part(s, 5, 2)

      # Everything before and after the department must be digits, and the department itself
      # either two digits or 2A / 2B; a letter anywhere else is a Structure error.
      if not is_digits(binary_part(s, 0, 5)) or
           not (is_digits(department) or department == "2A" or department == "2B") or
           not is_digits(binary_part(s, 7, 8)) do
        {:error, :structure}
      else
        # For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
        # whole island was department 20), turning the body into a plain 13-digit number.
        body =
          s
          |> binary_part(0, 13)
          |> :binary.replace("2A", "19", [:global])
          |> :binary.replace("2B", "18", [:global])

        # The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
        # taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
        if 97 - modulo(body, 97) == number(binary_part(s, 13, 2)) do
          :ok
        else
          {:error, :checksum}
        end
      end
  end
end
# TESTS
test "covers worked cases" do
  expect("A55081416802538", :structure)
  expect("055081416802538", :checksum)
end

# ==== turkiye-tc-kimlik-numarasi
defp validate_compact(s) do
  # Only digits (else Characters), exactly eleven (else Length).
  with :ok <- check_digits(s, [11]) do
    # Numbers are never issued with a leading zero (Structure).
    if String.starts_with?(s, "0") do
      {:error, :structure}
    else
      # Signed digit values, because the first check subtracts and can go negative.
      d = List.to_tuple(digits_of(s))
      # Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
      odd = elem(d, 0) + elem(d, 2) + elem(d, 4) + elem(d, 6) + elem(d, 8)
      # Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
      even = elem(d, 1) + elem(d, 3) + elem(d, 5) + elem(d, 7)

      cond do
        # First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
        # rem_euclid keeps the result in 0..10 even when the difference is negative.
        Integer.mod(odd * 7 - even, 10) != elem(d, 9) ->
          {:error, :checksum}

        # Second check digit (position 11): the last digit of the sum of the first ten digits.
        rem(Enum.sum(Enum.take(Tuple.to_list(d), 10)), 10) == elem(d, 10) ->
          :ok

        true ->
          {:error, :checksum}
      end
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("00000000146", :structure)
  expect("20000000146", :checksum)
end

# ==== bulgaria-edinen-grazhdanski-nomer
defp validate_compact(s) do
  # Only digits (else Characters), exactly ten (else Length).
  with :ok <- check_digits(s, [10]) do
    # Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
    d = digits_of(s)
    # Positions 1-2 are the year within the century.
    yy = field(binary_part(s, 0, 2))
    # Positions 3-4 are the month plus a century offset.
    month_field = field(binary_part(s, 2, 2))
    # 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
    # offset gives the real month; out-of-range values are caught by the date check below.
    {century, month} =
      cond do
        month_field > 40 -> {2000, month_field - 40}
        month_field > 20 -> {1800, month_field - 20}
        true -> {1900, month_field}
      end

    # Positions 5-6 are the day; the full date must exist in that year (else Date).
    if not is_calendar_date(century + yy, month, field(binary_part(s, 4, 2))) do
      {:error, :date}
    else
      # Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
      # modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
      # written as 0 (the extra modulo 10 does exactly that).
      check = rem(rem(weighted_sum(d, [2, 4, 8, 5, 10, 9, 7, 3, 6]), 11), 10)
      # The tenth digit must match; otherwise Checksum.
      if check == Enum.at(d, 9), do: :ok, else: {:error, :checksum}
    end
  end
end
# TESTS
test "checks century months and remainder ten" do
  expect("9921010012", :ok)
  expect("0042290016", :ok)
  expect("7501010010", :ok)
  expect("0022290016", :date)
  expect("7523169264", :checksum)
end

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

# ==== eesti-isikukood
defp validate_compact(s) do
  # Only digits (else Characters), exactly eleven (else Length).
  with :ok <- check_digits(s, [11]) do
    # Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    d = digits_of(s)
    first = hd(d)

    cond do
      # The first digit is 1-8: odd for men, even for women, with each pair naming a century
      # (1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s, 7-8 the 2100s). 0 or 9 is Structure.
      first not in 1..8 ->
        {:error, :structure}

      # Map each pair of first digits to its century: (d - 1) / 2 is 0, 1, 2 or 3.
      # Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
      not is_calendar_date(
        1800 + div(first - 1, 2) * 100 + field(binary_part(s, 1, 2)),
        field(binary_part(s, 3, 2)),
        field(binary_part(s, 5, 2))
      ) ->
        {:error, :date}

      # The eleventh digit is the two-pass Modulus-11 check shared with Lithuania.
      baltic_check(d) == Enum.at(d, 10) ->
        :ok

      true ->
        {:error, :checksum}
    end
  end
end

# The Estonian and Lithuanian check digit over the first ten digits of `d`: the weighted sum
# with weights 1 2 3 4 5 6 7 8 9 1 modulo 11; if that remainder is 10 (not a single digit), a
# second pass with weights 3 4 5 6 7 8 9 1 2 3; and if that is 10 as well, the check is 0.
defp baltic_check(d) do
  # First pass: first-level weights 1 to 9, then 1 again for the tenth digit.
  check = rem(weighted_sum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 1]), 11)

  # A remainder of 10 cannot be written as one digit, so the weights are shifted by two
  # (second-level weights 3 to 9, then 1 to 3) and the remainder taken again.
  if check == 10 do
    second = rem(weighted_sum(d, [3, 4, 5, 6, 7, 8, 9, 1, 2, 3]), 11)
    # If the second pass also gives 10, the check digit is defined as 0.
    if second == 10, do: 0, else: second
  else
    # The resulting single digit, 0 to 9.
    check
  end
end
# TESTS
test "checks two pass modulus11 and century" do
  expect("50002290013", :ok)
  expect("37605030064", :ok)
  expect("30001010060", :ok)
  expect("97605030299", :structure)
  expect("10002290013", :date)
  expect("37605030290", :checksum)
end

# ==== rodne-cislo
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

# ==== magyarorszag-taj-szam
defp validate_compact(s) do
  # Only digits (else Characters), exactly nine (else Length).
  with :ok <- check_digits(s, [9]) do
    # Digit values: d[0..8] the serial, d[8] the check digit.
    d = digits_of(s)

    # Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
    # must equal the ninth digit, otherwise Checksum.
    if rem(weighted_sum(d, [3, 7, 3, 7, 3, 7, 3, 7]), 10) == Enum.at(d, 8) do
      :ok
    else
      {:error, :checksum}
    end
  end
end
# TESTS
test "checks alternating three seven weights" do
  expect("111 111 110", :ok)
  expect("123 456 788", :ok)
  expect("111 111 111", :checksum)
end

# ==== rossiya-snils
defp validate_compact(s) do
  # Only digits (else Characters), exactly eleven (else Length).
  with :ok <- check_digits(s, [11]) do
    # Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
    sum = weighted_sum(digits_of(s), [9, 8, 7, 6, 5, 4, 3, 2, 1])
    # The two-digit check: the sum itself when it fits in two digits; otherwise the sum
    # modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
    # or 101 both end up as 00 through this rule.
    check =
      cond do
        sum < 100 -> sum
        rem(sum, 101) == 100 -> 0
        true -> rem(sum, 101)
      end

    # Positions 10-11 read as a two-digit number must match; otherwise Checksum.
    if check == number(binary_part(s, 9, 2)), do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "checks hundred and hundred one thresholds" do
  expect("112-233-445 95", :ok)
  expect("22222207800", :ok)
  expect("22222207900", :ok)
  expect("99999999093", :ok)
  expect("22222207801", :checksum)
end

# ==== suomi-henkilotunnus
defp validate_compact(s) do
  # Work on bytes so single positions can be matched directly.
  # Expected shape: eleven characters; positions 1-6 digits (DDMMYY); position 7 a century
  # sign (+, -, A-F, or U-Y, the extra 1900s signs introduced in 2023); positions 8-10
  # digits (individual number); position 11 a digit or upper-case check character.
  shape =
    case s do
      <<dmy::binary-size(6), sign, ind::binary-size(3), last>> ->
        Enum.all?(:binary.bin_to_list(s), &(&1 < 128)) and is_digits(dmy) and
          (sign in [?+, ?-] or sign in ?A..?F or sign in ?U..?Y) and is_digits(ind) and
          (last in ?0..?9 or last in ?A..?Z)

      _ ->
        false
    end

  # A string of the right length (in characters) has a wrong character somewhere, so it is
  # reported as Characters; any other length is Length.
  if not shape do
    if length(String.codepoints(s)) == 11, do: {:error, :characters}, else: {:error, :length}
  else
    <<_::binary-size(6), sign, _::binary-size(3), last>> = s
    # The century sign in position 7: + is the 1800s, A-F the 2000s, - and U-Y the 1900s.
    century =
      cond do
        sign == ?+ -> 1800
        sign in ?A..?F -> 2000
        true -> 1900
      end

    # Positions 8-10 are the individual number: 002-899 for ordinary numbers (odd for men,
    # even for women). 000 and 001 are unused and 900-999 are temporary numbers (Structure).
    serial = field(binary_part(s, 7, 3))

    cond do
      # Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
      not is_calendar_date(
        century + field(binary_part(s, 4, 2)),
        field(binary_part(s, 2, 2)),
        field(binary_part(s, 0, 2))
      ) ->
        {:error, :date}

      serial not in 2..899 ->
        {:error, :structure}

      true ->
        # The check is computed on the nine digits DDMMYYZZZ read as one number, with the
        # century sign left out.
        n = number(binary_part(s, 0, 6) <> binary_part(s, 7, 3))
        # The 31 check characters: the digits and the letters A-Y without G, I, O, Q and Z,
        # which are left out because they are easily confused with other characters.
        table = "0123456789ABCDEFHJKLMNPRSTUVWXY"
        # The remainder modulo 31 picks the character (it is always below 31, so the fallback
        # to 0 is never used).
        index = rem(n, 31)
        # Position 11 must be that character; otherwise Checksum.
        if :binary.at(table, index) == last, do: :ok, else: {:error, :checksum}
    end
  end
end

defp compact_unchecked(value) do
  # Only spaces are removed: "-" and "+" are century signs and must stay in the value.
  :binary.replace(value, " ", "", [:global])
end
# TESTS
test "covers prose example" do
  expect("311280-888Y", :ok)
end

test "checks century signs serial and leap year" do
  expect("131052+308T", :ok)
  expect("131052U308T", :ok)
  expect("290200A002C", :ok)
  expect("290200+002C", :date)
  expect("131052-001B", :structure)
  expect("131052-900T", :structure)
  expect("131052-308A", :checksum)
end

# ==== italia-codice-fiscale
# Omocodia: when two people would get the same code, digits are replaced (from the right)
# by these letters, L standing for 0, M for 1, ... V for 9.
@omocodia ~c"LMNPQRSTUV"
# Month letters: A January, B February, C March, D April, E May, H June, L July,
# M August, P September, R October, S November, T December.
@months ~c"ABCDEHLMPRST"
# Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
# value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
# letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
# fixed by the decree that defines the code. Even positions use the plain value.
@odd {1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25,
      24, 23}
defp validate_compact(s) do
  cond do
    # Only digits and upper-case letters may appear (else Characters).
    not is_upper_alnum(s) ->
      {:error, :characters}

    # Always sixteen characters (else Length).
    byte_size(s) != 16 ->
      {:error, :length}

    true ->
      b = List.to_tuple(:binary.bin_to_list(s))
      upper = fn c -> c in ?A..?Z end
      # A "numeric" position holds a digit or, after omocodia, its replacement letter.
      numeric = fn c -> c in ?0..?9 or c in @omocodia end
      # Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
      # 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
      # A letter where a number belongs, or vice versa, is a Structure error.
      shape =
        Enum.all?(0..5, &upper.(elem(b, &1))) and numeric.(elem(b, 6)) and
          numeric.(elem(b, 7)) and upper.(elem(b, 8)) and numeric.(elem(b, 9)) and
          numeric.(elem(b, 10)) and upper.(elem(b, 11)) and
          Enum.all?(12..14, &numeric.(elem(b, &1))) and upper.(elem(b, 15))

      if not shape do
        {:error, :structure}
      else
        # Read a numeric position back as its digit, undoing any omocodia replacement. The
        # position is always below 10, so the fallback to 0 is never used.
        digit = fn c ->
          case Enum.find_index(@omocodia, &(&1 == c)) do
            nil -> c - ?0
            i -> i
          end
        end

        # Position 9 must be one of the twelve month letters; any other letter is Date.
        month = Enum.find_index(@months, &(&1 == elem(b, 8)))
        # Positions 10-11 are the day of birth.
        day = digit.(elem(b, 9)) * 10 + digit.(elem(b, 10))
        # Women have 40 added to the day (41-71); remove it to get the real day.
        day = if day > 40, do: day - 40, else: day

        cond do
          month == nil ->
            {:error, :date}

          # The year in positions 7-8 has no century, so the month (index + 1) and day only
          # need to exist in some year, 29 February included (else Date).
          not is_month_day(month + 1, day) ->
            {:error, :date}

          true ->
            # Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
            # through the ODD table and even positions (index 1, 3, ...) at their plain value.
            # The check is computed on the characters as written, omocodia letters included.
            sum =
              Enum.sum(
                for i <- 0..14 do
                  c = elem(b, i)
                  # A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
                  value = if c in ?0..?9, do: c - ?0, else: c - ?A
                  if rem(i, 2) == 0, do: elem(@odd, value), else: value
                end
              )

            # The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
            if elem(b, 15) - ?A == rem(sum, 26), do: :ok, else: {:error, :checksum}
        end
      end
  end
end

defp compact_unchecked(value) do
  # Only spaces are removed; letters are not re-cased, so lower case is reported later.
  :binary.replace(value, " ", "", [:global])
end
# TESTS
test "covers worked cases" do
  expect("RSSMRA62B25E205I", :ok)
  expect("RSSMRA62B25E205Y", :checksum)
end

test "checks female day and omocodia" do
  expect("RSSMRA85T50A562W", :ok)
  expect("RSSMRA85T10A56NH", :ok)
  expect("RSSMRA85G10A562S", :date)
  expect("RSSMRA85B70A562S", :date)
  expect("RSSMRA85T101562S", :structure)
end

# ==== portugal-numero-de-identificacao-fiscal
defp validate_compact(s) do
  # Only digits (else Characters), exactly nine (else Length).
  with :ok <- check_digits(s, [9]) do
    # Digit values: d[0..8] the number, d[8] the check digit.
    d = digits_of(s)
    # Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    # remainder modulo 11, so 1 to 11.
    check = 11 - rem(weighted_sum(d, [9, 8, 7, 6, 5, 4, 3, 2]), 11)
    # 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    # must match; otherwise Checksum.
    if (if check >= 10, do: 0, else: check) == Enum.at(d, 8) do
      :ok
    else
      {:error, :checksum}
    end
  end
end
# TESTS
test "checks ten and eleven map to zero" do
  expect("123456789", :ok)
  expect("200000080", :ok)
  expect("200000020", :ok)
  expect("123456780", :checksum)
end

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

# ==== hrvatska-osobni-identifikacijski-broj
defp validate_compact(s) do
  # Only digits (else Characters), exactly eleven (else Length).
  with :ok <- check_digits(s, [11]) do
    # Digit values: d[0..10] the random number, d[10] the check digit. The OIB carries no
    # date or other meaning, so the check is the only rule.
    d = digits_of(s)
    # ISO 7064 MOD 11,10 is a hybrid system: start with 10, and for each digit add it modulo
    # 10 (with 0 replaced by 10), then double modulo 11.
    a =
      Enum.reduce(Enum.take(d, 10), 10, fn n, a ->
        # Add the digit modulo 10.
        a = rem(a + n, 10)
        # Use 10 instead of 0, so the doubling below never collapses to 0.
        a = if a == 0, do: 10, else: a
        # Double modulo 11.
        rem(a * 2, 11)
      end)

    # The check digit is 11 minus the final value, with 10 written as 0.
    check = if 11 - a == 10, do: 0, else: 11 - a
    # The eleventh digit must match; otherwise Checksum.
    if check == Enum.at(d, 10), do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "checks iso7064 mod 11 10" do
  expect("69435151530", :ok)
  expect("10000000000", :ok)
  expect("69435151531", :checksum)
end

# ==== slovenija-emso
defp validate_compact(s) do
  # Only digits (else Characters), exactly thirteen (else Length).
  with :ok <- check_digits(s, [13]) do
    # Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
    d = digits_of(s)
    # Positions 5-7 are the last three digits of the year of birth.
    yyy = field(binary_part(s, 4, 3))
    # Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
    # is 1976).
    year = if yyy < 100, do: 2000 + yyy, else: 1000 + yyy

    # Positions 3-4 month and 1-2 day; the full date must exist (else Date).
    if not is_calendar_date(year, field(binary_part(s, 2, 2)), field(binary_part(s, 0, 2))) do
      {:error, :date}
    else
      # Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
      # minus the remainder modulo 11, with 11 written as 0.
      check =
        case 11 - rem(weighted_sum(d, [7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2]), 11) do
          11 -> 0
          n -> n
        end

      # A check of 10 cannot be written as one digit, so it is never issued; otherwise the
      # thirteenth digit must match. Both failures are Checksum.
      if check != 10 and check == Enum.at(d, 12), do: :ok, else: {:error, :checksum}
    end
  end
end
# TESTS
test "checks millennium year and unissued ten" do
  expect("2902000500004", :ok)
  expect("0101006500030", :ok)
  expect("0101006500090", :checksum)
  expect("2902900500004", :date)
end

# ==== romania-cod-numeric-personal
defp validate_compact(s) do
  # Only digits (else Characters), exactly thirteen (else Length).
  with :ok <- check_digits(s, [13]) do
    # Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
    # d[12] check digit.
    d = digits_of(s)
    # Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
    # Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
    county = field(binary_part(s, 7, 2))
    # Positions 4-5 are the month and 6-7 the day of birth.
    month = field(binary_part(s, 3, 2))
    day = field(binary_part(s, 5, 2))
    # The first digit gives the century for citizens: odd for men, even for women, with
    # 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
    # foreigners) the century is not encoded.
    century =
      case hd(d) do
        c when c in [1, 2] -> 1900
        c when c in [3, 4] -> 1800
        c when c in [5, 6] -> 2000
        _ -> nil
      end

    # With a known century the full date (year from positions 2-3) must exist; without one
    # the month and day only need to exist in some year, 29 February included.
    date_ok = fn ->
      case century do
        nil -> is_month_day(month, day)
        c -> is_calendar_date(c + field(binary_part(s, 1, 2)), month, day)
      end
    end

    cond do
      # The first digit is 1-9; 0 is never used (Structure).
      hd(d) == 0 ->
        {:error, :structure}

      not (county in 1..46 or county == 51 or county == 52) ->
        {:error, :structure}

      # An impossible date is reported as Date.
      not date_ok.() ->
        {:error, :date}

      true ->
        # The check uses the fixed key 279146358279 as weights over the first twelve digits,
        # modulo 11.
        remainder = rem(weighted_sum(d, [2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9]), 11)

        # A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
        # which must match position 13 (else Checksum).
        if (if remainder == 10, do: 1, else: remainder) == Enum.at(d, 12) do
          :ok
        else
          {:error, :checksum}
        end
    end
  end
end
# TESTS
test "checks counties foreigners and remainder ten" do
  expect("5000229510010", :ok)
  expect("7990229010012", :ok)
  expect("1800101010041", :ok)
  expect("0800101221144", :structure)
  expect("1800101471144", :structure)
  expect("3000229010010", :date)
  expect("1800101221145", :checksum)
end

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

# ==== island-kennitala
defp validate_compact(s) do
  # Only digits (else Characters), exactly ten (else Length).
  with :ok <- check_digits(s, [10]) do
    # Digit values: d[0..6] DDMMYY, d[6..8] random, d[8] check digit, d[9] century.
    d = digits_of(s)
    # The last digit gives the century: 8 the 1800s, 9 the 1900s, 0 the 2000s. Any other
    # value is not used (Structure).
    century =
      case Enum.at(d, 9) do
        8 -> 1800
        9 -> 1900
        0 -> 2000
        _ -> nil
      end

    # Positions 1-2 are the day of birth, or for an organisation the day of founding plus 40.
    day = field(binary_part(s, 0, 2))
    # Remove the organisation offset to get the real day.
    day = if day > 40, do: day - 40, else: day

    cond do
      century == nil ->
        {:error, :structure}

      # Positions 5-6 year and 3-4 month; the full date must exist (else Date).
      not is_calendar_date(century + field(binary_part(s, 4, 2)), field(binary_part(s, 2, 2)), day) ->
        {:error, :date}

      true ->
        # Weights 3 2 7 6 5 4 3 2 over the first eight digits; the check is 11 minus the
        # remainder modulo 11, with 11 written as 0.
        check =
          case 11 - rem(weighted_sum(d, [3, 2, 7, 6, 5, 4, 3, 2]), 11) do
            11 -> 0
            n -> n
          end

        # A check of 10 is never issued; otherwise the ninth digit must match (else Checksum).
        if check != 10 and check == Enum.at(d, 8), do: :ok, else: {:error, :checksum}
    end
  end
end
# TESTS
test "checks organisation day century and ten" do
  expect("5201740019", :ok)
  expect("2902000080", :ok)
  expect("1201740709", :checksum)
  expect("1201743391", :structure)
  expect("2902000088", :date)
end

# ==== deutschland-krankenversichertennummer
defp validate_compact(s) do
  cond do
    # Only digits and upper-case letters may appear (else Characters).
    not is_upper_alnum(s) ->
      {:error, :characters}

    # Always ten characters (else Length).
    byte_size(s) != 10 ->
      {:error, :length}

    # Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    # A letter elsewhere or a digit in front is Structure.
    :binary.at(s, 0) not in ?A..?Z or not is_digits(binary_part(s, 1, 9)) ->
      {:error, :structure}

    true ->
      # The letter's place in the alphabet, 1 (A) to 26 (Z).
      position = :binary.at(s, 0) - ?A + 1
      # Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
      # ... followed by the eight serial digits, giving the ten digits that are checked.
      digits = [div(position, 10), rem(position, 10)] ++ digits_of(binary_part(s, 1, 8))
      # Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
      # doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
      sum =
        digits
        |> Enum.with_index()
        |> Enum.map(fn {n, i} ->
          product = n * if(rem(i, 2) == 0, do: 1, else: 2)
          div(product, 10) + rem(product, 10)
        end)
        |> Enum.sum()

      # The last digit of the sum is the check digit in position 10 (else Checksum).
      if rem(sum, 10) == :binary.at(s, 9) - ?0, do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "covers worked cases" do
  expect("0123456780", :structure)
end

# ==== polska-numer-identyfikacji-podatkowej
defp validate_compact(s) do
  # Only digits (else Characters), exactly ten (else Length).
  with :ok <- check_digits(s, [10]) do
    # Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
    d = digits_of(s)
    # The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
    remainder = rem(weighted_sum(d, [6, 5, 7, 2, 3, 4, 5, 6, 7]), 11)
    # The remainder is the check digit; 10 cannot be one digit, so such numbers are never
    # issued. A mismatch or a 10 is Checksum.
    if remainder != 10 and remainder == Enum.at(d, 9), do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "covers worked cases" do
  expect("0234563218", :checksum)
end

# ==== united-kingdom-national-insurance-number
defp validate_compact(s) do
  cond do
    # Only digits and upper-case letters may appear (else Characters).
    not is_upper_alnum(s) ->
      {:error, :characters}

    # Two prefix letters, six digits and one suffix letter: nine characters (else Length).
    byte_size(s) != 9 ->
      {:error, :length}

    true ->
      <<b0, b1, _::binary-size(6), b8>> = s
      # A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
      # never used because they are easily misread.
      first_ok = fn c -> c in ?A..?Z and c not in ~c"DFIQUV" end
      # Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
      # digits. Position 9: the suffix A, B, C or D.
      shape =
        first_ok.(b0) and first_ok.(b1) and b1 != ?O and is_digits(binary_part(s, 2, 6)) and
          b8 in ?A..?D

      # Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
      # (the last is used for temporary numbers). A bad shape or one of these is Structure.
      if not shape or binary_part(s, 0, 2) in ["BG", "GB", "KN", "NK", "NT", "TN", "ZZ"] do
        {:error, :structure}
      else
        # There is no check digit, so the shape is all that can be verified.
        :ok
      end
  end
end
# TESTS
test "covers prose example" do
  expect("AB123456A", :ok)
end

# ==== danmark-personnummer
defp validate_compact(s) do
  # Only digits (else Characters), exactly ten (else Length).
  with :ok <- check_digits(s, [10]) do
    # Positions 5-6 are the year within the century.
    yy = field(binary_part(s, 4, 2))
    # Position 7, the first of the four serial digits, encodes the century.
    d7 = field(binary_part(s, 6, 1))
    # CPR rules: 0-3 always the 1900s; 4 and 9 the 2000s for years 00-36 and the 1900s for
    # 37-99; 5-8 the 2000s for years 00-57 and the 1800s for 58-99.
    century =
      cond do
        d7 in 0..3 -> 1900
        d7 in [4, 9] -> if yy <= 36, do: 2000, else: 1900
        true -> if yy <= 57, do: 2000, else: 1800
      end

    # Positions 3-4 month and 1-2 day; the full date must exist (else Date). The last digit
    # (odd for men, even for women) is not a check digit for numbers issued since 2007, so
    # no checksum is enforced.
    if is_calendar_date(century + yy, field(binary_part(s, 2, 2)), field(binary_part(s, 0, 2))) do
      :ok
    else
      {:error, :date}
    end
  end
end
# TESTS
test "checks seventh digit century matrix" do
  expect("290200-4000", :ok)
  expect("290200-0000", :date)
  expect("290258-5000", :date)
  expect("290240-9000", :ok)
end

# ==== espana-codigo-de-identificacion-fiscal
defp validate_compact(s) do
  cond do
    # Only digits and upper-case letters may appear (else Characters).
    not is_upper_alnum(s) ->
      {:error, :characters}

    # Eight digits plus one letter: nine characters (else Length).
    byte_size(s) != 9 ->
      {:error, :length}

    # Positions 1-8 must be digits and position 9 a letter (else Structure).
    not is_digits(binary_part(s, 0, 8)) or :binary.at(s, 8) not in ?A..?Z ->
      {:error, :structure}

    true ->
      # The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
      # I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
      table = "TRWAGMYFPDXBNJZSQVHLCKE"
      # The eight-digit number modulo 23 picks the letter (always below 23, so the fallback
      # to 0 is never used).
      index = rem(number(binary_part(s, 0, 8)), 23)
      # Position 9 must be that letter; otherwise Checksum.
      if :binary.at(table, index) == :binary.at(s, 8), do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "covers worked cases" do
  expect("99111222J", :ok)
  expect("99111222M", :checksum)
end

# ==== nederland-burgerservice-nummer
defp validate_compact(s) do
  # Only digits (else Characters), exactly nine (else Length).
  with :ok <- check_digits(s, [9]) do
    # Signed digit values, because the last digit has a negative weight.
    d = digits_of(s)
    # The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
    # ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
    sum = d |> Enum.zip([9, 8, 7, 6, 5, 4, 3, 2, -1]) |> Enum.map(fn {a, w} -> a * w end) |> Enum.sum()
    # The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
    # issued. Either failure is Checksum.
    if rem(sum, 11) == 0 and sum != 0, do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "checks elfproef and rejects all zeros" do
  expect("111222333", :ok)
  expect("000000000", :checksum)
  expect("111222334", :checksum)
end

# ==== luxembourg-matricule
defp validate_compact(s) do
  # Only digits (else Characters), exactly thirteen (else Length).
  with :ok <- check_digits(s, [13]) do
    # Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
    # date must exist (else Date).
    if not is_calendar_date(
         field(binary_part(s, 0, 4)),
         field(binary_part(s, 4, 2)),
         field(binary_part(s, 6, 2))
       ) do
      {:error, :date}
    else
      # Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
      # together must pass the Luhn test.
      luhn = luhn_valid(binary_part(s, 0, 12))
      # Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
      # digit), so it is tested on those eleven followed by the last digit.
      verhoeff = verhoeff_valid(binary_part(s, 0, 11) <> binary_part(s, 12, 1))
      # Both check digits must hold; either failing is Checksum.
      if luhn and verhoeff, do: :ok, else: {:error, :checksum}
    end
  end
end
# TESTS
test "rejects each check digit" do
  # The example with its Luhn digit (position 12) changed from 3 to 4.
  expect("1893120105742", :checksum)
  # The example with its Verhoeff digit (position 13) changed from 2 to 3.
  expect("1893120105733", :checksum)
  # Month 13 does not exist, so the date rule fires before either check digit.
  expect("1893130105732", :date)
end

test "covers worked cases" do
  expect("189312010573", :length)
end
