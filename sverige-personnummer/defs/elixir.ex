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
