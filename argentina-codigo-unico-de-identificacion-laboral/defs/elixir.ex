# ==== argentina-codigo-unico-de-identificacion-laboral
defp validate_compact(s) do
  # A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
  with :ok <- check_digits(s, [11]) do
    # Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    # yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if binary_part(s, 0, 2) not in ["20", "23", "24", "27", "30", "33", "34"] do
      {:error, :structure}
    else
      d = digits_of(s)
      # Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
      # before the check digit). The check is 11 minus the remainder, with 11 written as 0.
      check =
        case 11 - rem(weighted_sum(d, [5, 4, 3, 2, 7, 6, 5, 4, 3, 2]), 11) do
          11 -> 0
          v -> v
        end

      # A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
      # 10 here means no valid number exists. Otherwise digit 11 must equal the check.
      if check != 10 and check == Enum.at(d, 10), do: :ok, else: {:error, :checksum}
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("2012345678", :length)
  expect("00123456786", :structure)
  expect("30123456786", :checksum)
end
