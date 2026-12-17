# ==== bharat-permanent-account-number
defp validate_compact(s) do
  cond do
    # Only digits and upper-case letters may appear.
    not is_upper_alnum(s) ->
      {:error, :characters}

    # A PAN is exactly ten characters.
    byte_size(s) != 10 ->
      {:error, :length}

    # Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    not (is_upper(binary_part(s, 0, 5)) and is_digits(binary_part(s, 5, 4)) and
             is_upper(binary_part(s, 9, 1))) ->
      {:error, :structure}

    # Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    # Either failure is Structure. The check letter is not checked.
    :binary.at(s, 3) in ~c"ABCFGHJLPT" and field(binary_part(s, 5, 4)) != 0 ->
      :ok

    true ->
      {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("ABCPE1234", :length)
  expect("ABCPE12345", :structure)
  expect("ABCXE1234F", :structure)
  expect("ABCPE0000F", :structure)
  expect("ABCCE1234F", :ok)
end
