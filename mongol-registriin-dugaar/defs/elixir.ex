# ==== mongol-registriin-dugaar
defp validate_compact(s) do
  # The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү, as code
  # points.
  letters = String.to_charlist("АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ")
  letter = fn c -> c in letters end
  # The code points of the value; a value that is not valid UTF-8 cannot be a Rust string, and
  # is rejected as Characters with an empty list.
  chars = if String.valid?(s), do: String.to_charlist(s), else: []

  cond do
    # Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
    # fails too); anything else is Characters.
    chars == [] or not Enum.all?(chars, fn c -> c in ?0..?9 or letter.(c) end) ->
      {:error, :characters}

    # Two letters and eight digits: ten characters (not bytes), else Length.
    length(chars) != 10 ->
      {:error, :length}

    # Characters 0-1 are letters and 2-9 digits; anything else is Structure.
    not (letter.(Enum.at(chars, 0)) and letter.(Enum.at(chars, 1)) and
             Enum.all?(Enum.drop(chars, 2), fn c -> c in ?0..?9 end)) ->
      {:error, :structure}

    true ->
      # The eight digits, now ASCII, so byte positions are character positions.
      d = List.to_string(Enum.drop(chars, 2))
      # A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
      month = field(binary_part(d, 2, 2))

      {year, month} =
        if month > 20,
          do: {2000 + field(binary_part(d, 0, 2)), month - 20},
          else: {1900 + field(binary_part(d, 0, 2)), month}

      # The birth date must be a real day, else Date. The control digit is not checked.
      if is_calendar_date(year, month, field(binary_part(d, 4, 2))),
        do: :ok,
        else: {:error, :date}
  end
end
# TESTS
test "covers worked cases" do
  expect("УБ9001011", :length)
  expect("У190010112", :structure)
  expect("УБ90130112", :date)
  expect("ӨҮ02270934", :ok)
  expect("уб90010112", :characters)
  expect("UB90010112", :characters)
end
