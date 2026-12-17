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
