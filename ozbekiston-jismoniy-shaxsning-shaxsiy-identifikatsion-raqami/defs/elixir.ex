# ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
defp validate_compact(s) do
  # Digits only (else Characters), fourteen of them (else Length).
  with :ok <- check_digits(s, [14]) do
    # Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    # other values are a Structure error. No check digit is applied because none is published.
    if :binary.at(s, 0) in ?1..?6, do: :ok, else: {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("3123456789012", :length)
  expect("01234567890123", :structure)
end
