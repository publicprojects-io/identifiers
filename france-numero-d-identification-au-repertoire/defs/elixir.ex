# ==== france-numero-d-identification-au-repertoire
defp validate_compact(s) do
  cond do
    # The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    # including lower case, or an empty string, is a Characters error.
    s == "" or not Enum.all?(:binary.bin_to_list(s), &(&1 in ?0..?9 or &1 == ?A or &1 == ?B)) ->
      {:error, :characters}

    # Thirteen-character body plus a two-digit key.
    byte_size(s) != 15 ->
      {:error, :length}

    true ->
      # Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
      # 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
      # may hold a letter.
      department = binary_part(s, 5, 2)

      # Everything before and after the department must be digits, and the department itself
      # either two digits or 2A / 2B; a letter anywhere else is a Structure error.
      if not is_digits(binary_part(s, 0, 5)) or
           not (is_digits(department) or department == "2A" or department == "2B") or
           not is_digits(binary_part(s, 7, 8)) do
        {:error, :structure}
      else
        # For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
        # whole island was department 20), turning the body into a plain 13-digit number.
        body =
          s
          |> binary_part(0, 13)
          |> :binary.replace("2A", "19", [:global])
          |> :binary.replace("2B", "18", [:global])

        # The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
        # taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
        if 97 - modulo(body, 97) == number(binary_part(s, 13, 2)) do
          :ok
        else
          {:error, :checksum}
        end
      end
  end
end
# TESTS
test "covers worked cases" do
  expect("A55081416802538", :structure)
  expect("055081416802538", :checksum)
end
