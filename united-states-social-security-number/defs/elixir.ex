# ==== united-states-social-security-number
defp validate_compact(s) do
  # An SSN is nine digits.
  with :ok <- check_digits(s, [9]) do
    # Digits 1-3 are the area number.
    area = field(binary_part(s, 0, 3))
    # The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    # (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    # Structure; there is no checksum, so nothing else can be verified.
    if area == 0 or area == 666 or area >= 900 or binary_part(s, 3, 2) == "00" or
         binary_part(s, 5, 4) == "0000" do
      {:error, :structure}
    else
      :ok
    end
  end
end
# TESTS
test "checks excluded area group and serial" do
  expect("123-45-6789", :ok)
  expect("000-45-6789", :structure)
  expect("666-45-6789", :structure)
  expect("900-45-6789", :structure)
  expect("123-00-6789", :structure)
  expect("123-45-0000", :structure)
end
