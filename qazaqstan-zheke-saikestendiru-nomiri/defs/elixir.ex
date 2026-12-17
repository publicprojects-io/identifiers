# ==== qazaqstan-zheke-saikestendiru-nomiri
defp validate_compact(s) do
  # An IIN is twelve digits.
  with :ok <- check_digits(s, [12]) do
    d = digits_of(s)
    d6 = Enum.at(d, 6)
    # Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else Structure.
    if d6 < 1 or d6 > 6 do
      {:error, :structure}
    else
      # Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
      century = 1800 + div(d6 - 1, 2) * 100
      # Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
      # date, leap years included, can be checked; an impossible date is Date.
      if not is_calendar_date(
           century + field(binary_part(s, 0, 2)),
           field(binary_part(s, 2, 2)),
           field(binary_part(s, 4, 2))
         ) do
        {:error, :date}
      else
        # First pass: the first eleven digits weighted 1 to 11, modulo 11.
        check = rem(weighted_sum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]), 11)
        # A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
        # (3 to 11, then 1, 2).
        check =
          if check == 10,
            do: rem(weighted_sum(d, [3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2]), 11),
            else: check

        # If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
        # the check. Either failure is Checksum.
        if check != 10 and check == Enum.at(d, 11), do: :ok, else: {:error, :checksum}
      end
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("050101300016", :checksum)
end
