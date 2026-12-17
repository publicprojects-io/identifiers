# ==== hanguk-jumin-deungnok-beonho
defp validate_compact(s) do
  # Digits only (else Characters), thirteen of them (else Length).
  with :ok <- check_digits(s, [13]) do
    # Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    # 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    century =
      case :binary.at(s, 6) do
        c when c in [?9, ?0] -> 1800
        c when c in [?1, ?2, ?5, ?6] -> 1900
        _ -> 2000
      end

    # Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    # must exist, else a Date error. The legacy check digit is not applied because numbers
    # issued since October 2020 no longer satisfy it.
    if is_calendar_date(
         century + field(binary_part(s, 0, 2)),
         field(binary_part(s, 2, 2)),
         field(binary_part(s, 4, 2))
       ) do
      :ok
    else
      {:error, :date}
    end
  end
end
# TESTS
test "uses the century digit" do
  # Century digit 3 means 2000, a leap year, so 29 February exists.
  expect("000229-3000000", :ok)
  # Century digit 1 means 1900, not a leap year, so 29 February does not exist.
  expect("000229-1000000", :date)
end

test "covers worked cases" do
  expect("800101123456", :length)
end
