# ==== australia-individual-healthcare-identifier
defp validate_compact(s) do
  # An IHI is sixteen digits, in the same format as a card number.
  with :ok <- check_digits(s, [16]) do
    cond do
      # 80036 is the Australian healthcare issuer prefix and the following 0 marks an
      # individual (providers and organisations use 1 and 2); any other start is Structure.
      not String.starts_with?(s, "800360") -> {:error, :structure}
      # The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
      luhn_valid(s) -> :ok
      true -> {:error, :checksum}
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("800360876543210", :length)
  expect("0003608765432109", :structure)
  expect("8003600765432109", :checksum)
end
