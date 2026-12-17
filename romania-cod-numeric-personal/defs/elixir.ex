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
