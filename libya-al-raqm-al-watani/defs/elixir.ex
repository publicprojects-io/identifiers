# ==== libya-al-raqm-al-watani
defp validate_compact(s) do
  # A national number is twelve digits.
  with :ok <- check_digits(s, [12]) do
    cond do
      # The first digit is the sex: 1 male, 2 female; anything else is Structure.
      :binary.at(s, 0) not in [?1, ?2] -> {:error, :structure}
      # Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
      # check digit is not checked because its algorithm is not published.
      field(binary_part(s, 1, 4)) in 1900..2099 -> :ok
      true -> {:error, :structure}
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("11980001234", :length)
  expect("319800012345", :structure)
  expect("118800012345", :structure)
  expect("220050012345", :ok)
end
