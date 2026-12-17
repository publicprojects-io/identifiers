# ==== bharat-aadhaar
defp validate_compact(s) do
  # An Aadhaar number is always twelve digits.
  with :ok <- check_digits(s, [12]) do
    cond do
      # UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
      # issued, so it is reported as Structure.
      String.starts_with?(s, "0") or String.starts_with?(s, "1") ->
        {:error, :structure}

      # The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
      # every swap of adjacent digits. A failure is reported as Checksum.
      verhoeff_valid(s) ->
        :ok

      true ->
        {:error, :checksum}
    end
  end
end
# TESTS
test "rejects a leading one and a wrong check" do
  # A leading 1 is never issued, so the structure rule fires before the checksum is computed.
  expect("1341 2341 2346", :structure)
  # The example number with its last digit changed fails the Verhoeff check.
  expect("2341 2341 2345", :checksum)
end
