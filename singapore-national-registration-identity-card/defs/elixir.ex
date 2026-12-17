# ==== singapore-national-registration-identity-card
defp validate_compact(s) do
  cond do
    # Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    not is_upper_alnum(s) ->
      {:error, :characters}

    # Prefix letter, seven digits and check letter: nine characters.
    byte_size(s) != 9 ->
      {:error, :length}

    true ->
      b0 = :binary.at(s, 0)
      b8 = :binary.at(s, 8)
      # Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
      # F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
      # position 9 is a letter. Characters in the wrong places are Structure.
      if b0 not in [?S, ?T, ?F, ?G] or not is_digits(binary_part(s, 1, 7)) or b8 not in ?A..?Z do
        {:error, :structure}
      else
        # The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
        # from the 1900s series (S and F) for the same seven digits.
        offset = if b0 in [?T, ?G], do: 4, else: 0
        # The seven digits are weighted 2 7 6 5 4 3 2 from the left.
        sum = weighted_sum(digits_of(binary_part(s, 1, 7)), [2, 7, 6, 5, 4, 3, 2]) + offset
        # The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
        # (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
        table = if b0 in [?S, ?T], do: "JZIHGFEDCBA", else: "XWUTRQPNMLK"
        # The looked-up letter must equal the ninth character, else Checksum.
        if :binary.at(table, rem(sum, 11)) == b8, do: :ok, else: {:error, :checksum}
      end
  end
end
# TESTS
test "covers worked cases" do
  expect("S1234567", :length)
  expect("01234567D", :structure)
  expect("F1234567D", :checksum)
end
