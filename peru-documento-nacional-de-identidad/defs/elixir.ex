# ==== peru-documento-nacional-de-identidad
defp validate_compact(s) do
  cond do
    # Only digits and upper-case letters may appear (the check character can be a letter).
    not is_upper_alnum(s) ->
      {:error, :characters}

    # Eight digits alone, or eight digits plus the check character.
    byte_size(s) != 8 and byte_size(s) != 9 ->
      {:error, :length}

    # The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    # Characters because the number part allows only digits.
    not is_digits(binary_part(s, 0, 8)) ->
      {:error, :characters}

    # Without the optional check character there is nothing more to verify.
    byte_size(s) == 8 ->
      :ok

    true ->
      # r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
      # the two equivalent check tables below.
      r = rem(weighted_sum(digits_of(binary_part(s, 0, 8)), [3, 2, 7, 6, 5, 4, 3, 2]), 11)
      check = :binary.at(s, 8)
      # The check may be printed as a digit (table 65432110987) or as a letter (table
      # KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
      if :binary.at("65432110987", r) == check or :binary.at("KJIHGFEDCBA", r) == check,
        do: :ok,
        else: {:error, :checksum}
  end
end
# TESTS
test "accepts with or without the check character" do
  # The bare eight-digit number has no check to fail.
  expect("10117410", :ok)
  # The letter form of the check character is accepted (G pairs with digit 2).
  expect("10117410-G", :ok)
  # A wrong check digit is rejected.
  expect("10117410-3", :checksum)
end

test "covers worked cases" do
  expect("1011741020", :length)
end
