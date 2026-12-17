# ==== ecuador-cedula-de-identidad
defp validate_compact(s) do
  # A cédula is exactly ten digits.
  with :ok <- check_digits(s, [10]) do
    d = digits_of(s)
    # Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    # Ecuadorians registered abroad.
    province = field(binary_part(s, 0, 2))
    # Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    # the RUC numbering). A bad province or third digit is reported as Structure.
    if not ((province >= 1 and province <= 24) or province == 30) or Enum.at(d, 2) > 5 do
      {:error, :structure}
    else
      # Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
      # A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
      sum =
        d
        |> Enum.take(9)
        |> Enum.with_index()
        |> Enum.map(fn {v, i} ->
          # Even positions (first, third, ...) are doubled; odd positions are kept.
          product = v * if(rem(i, 2) == 0, do: 2, else: 1)
          # Reduce a product of 10 to 18 to its digit sum.
          if product > 9, do: product - 9, else: product
        end)
        |> Enum.sum()

      # The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
      if rem(10 - rem(sum, 10), 10) == Enum.at(d, 9), do: :ok, else: {:error, :checksum}
    end
  end
end
# TESTS
test "checks province abroad and person digit" do
  expect("1710034065", :ok)
  expect("3010034068", :ok)
  expect("2510034065", :structure)
  expect("1760034065", :structure)
  expect("1710034066", :checksum)
end
