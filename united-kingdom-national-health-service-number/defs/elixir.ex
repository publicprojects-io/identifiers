# ==== united-kingdom-national-health-service-number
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
