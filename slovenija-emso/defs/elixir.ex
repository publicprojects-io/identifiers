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
