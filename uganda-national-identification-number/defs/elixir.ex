# ==== uganda-national-identification-number
defp validate_compact(s) do
  cond do
    # Only digits and upper-case letters may appear.
    not is_upper_alnum(s) ->
      {:error, :characters}

    # A NIN is exactly fourteen characters.
    byte_size(s) != 14 ->
      {:error, :length}

    # Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    # is Structure.
    is_upper(binary_part(s, 0, 2)) and is_digits(binary_part(s, 2, 8)) ->
      :ok

    true ->
      {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("CM90123456ABC", :length)
  expect("C190123456ABCD", :structure)
  expect("CM9012345AABCD", :structure)
  expect("CF85012345678X", :ok)
end
