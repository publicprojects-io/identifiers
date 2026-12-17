# ==== liechtenstein-national-identity-card-number
defp validate_compact(s) do
  # Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
  # The error reported is the one from the 2+9 attempt. No check digit is published.
  case letters_then_digits(s, 2, 8) do
    :ok -> :ok
    _ -> letters_then_digits(s, 2, 9)
  end
end

# Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
# a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
# `Length`, and letters and digits in the wrong places are `Structure`.
defp letters_then_digits(s, letters, digits) do
  cond do
    # Reject anything outside digits and upper-case letters first.
    not is_upper_alnum(s) ->
      {:error, :characters}

    # The total length is fixed by the layout.
    byte_size(s) != letters + digits ->
      {:error, :length}

    # The prefix must be all letters and the rest all digits.
    is_upper(binary_part(s, 0, letters)) and is_digits(binary_part(s, letters, digits)) ->
      :ok

    true ->
      {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("ID0221435860", :length)
  expect("0D022143586", :structure)
end
