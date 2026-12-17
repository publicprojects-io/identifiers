# ==== hong-kong-identity-card
defp validate_compact(s) do
  # Only upper-case letters and digits remain once separators and brackets are removed.
  if not is_upper_alnum(s) do
    {:error, :characters}
  else
    n = byte_size(s)
    # The number of leading letters: one for most cards, two for some later series.
    letters = s |> :binary.bin_to_list() |> Enum.take_while(&(&1 in ?A..?Z)) |> length()
    last = :binary.at(s, n - 1)
    # The layout: one or two letters, then six digits, then the check character (a digit or
    # A for the value 10), so the total length is the letter count plus seven.
    shape =
      letters >= 1 and letters <= 2 and
        n == letters + 7 and
        is_digits(binary_part(s, letters, 6)) and
        (last in ?0..?9 or last == ?A)

    # At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if not shape do
      if n >= 8 and n <= 9, do: {:error, :structure}, else: {:error, :length}
    else
      # Letter values: A is 10 through Z at 35.
      letter = fn c -> c - ?A + 10 end
      # The checksum always uses two letter slots. With one letter the empty first slot counts
      # as a space, value 36; with two letters both are converted. b[letters - 1] is the last
      # letter.
      values = [
        if(letters == 1, do: 36, else: letter.(:binary.at(s, 0))),
        letter.(:binary.at(s, letters - 1))
      ]

      # Then the six digits, giving eight values in all.
      values = values ++ digits_of(binary_part(s, letters, 6))
      # The eight values are weighted 9 down to 2 from the left.
      sum = weighted_sum(values, [9, 8, 7, 6, 5, 4, 3, 2])
      # The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
      # 1 to 9 are written as that digit.
      expected =
        case 11 - rem(sum, 11) do
          11 -> ?0
          10 -> ?A
          v -> ?0 + v
        end

      # The computed character must equal the last character, else Checksum.
      if expected == last, do: :ok, else: {:error, :checksum}
    end
  end
end

defp compact_unchecked(value) do
  # Remove the usual separators, then the brackets printed around the check digit, so
  # "A123456(3)" becomes "A1234563".
  for <<b <- strip_separators(value)>>, b not in [?(, ?)], into: "", do: <<b>>
end
# TESTS
test "checks one and two letter prefixes" do
  expect("A123456(3)", :ok)
  expect("AB123402(A)", :ok)
  expect("A123404(0)", :ok)
  expect("ABC12345(6)", :structure)
  expect("A123456(B)", :structure)
  expect("A123456(4)", :checksum)
end
