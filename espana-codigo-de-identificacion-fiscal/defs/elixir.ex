# ==== espana-codigo-de-identificacion-fiscal
defp validate_compact(s) do
  cond do
    # Only digits and upper-case letters may appear (else Characters).
    not is_upper_alnum(s) ->
      {:error, :characters}

    # Eight digits plus one letter: nine characters (else Length).
    byte_size(s) != 9 ->
      {:error, :length}

    # Positions 1-8 must be digits and position 9 a letter (else Structure).
    not is_digits(binary_part(s, 0, 8)) or :binary.at(s, 8) not in ?A..?Z ->
      {:error, :structure}

    true ->
      # The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
      # I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
      table = "TRWAGMYFPDXBNJZSQVHLCKE"
      # The eight-digit number modulo 23 picks the letter (always below 23, so the fallback
      # to 0 is never used).
      index = rem(number(binary_part(s, 0, 8)), 23)
      # Position 9 must be that letter; otherwise Checksum.
      if :binary.at(table, index) == :binary.at(s, 8), do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "covers worked cases" do
  expect("99111222J", :ok)
  expect("99111222M", :checksum)
end
