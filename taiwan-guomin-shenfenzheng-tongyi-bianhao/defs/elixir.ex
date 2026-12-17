# ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
defp validate_compact(s) do
  cond do
    # Only upper-case letters and digits occur; anything else is Characters.
    not is_upper_alnum(s) ->
      {:error, :characters}

    # One letter and nine digits: ten characters.
    byte_size(s) != 10 ->
      {:error, :length}

    true ->
      b0 = :binary.at(s, 0)
      # Position 1 is the letter of the city or county of first registration. Position 2 is the
      # sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
      # ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
      if b0 not in ?A..?Z or :binary.at(s, 1) not in [?1, ?2, ?8, ?9] or
           not is_digits(binary_part(s, 1, 9)) do
        {:error, :structure}
      else
        # The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
        # and sit out of alphabetical order, I=34 and O=35).
        letters = "ABCDEFGHJKLMNPQRSTUVXYWZIO"
        # The two-digit code for the first letter (its index in that order plus 10).
        position =
          case :binary.match(letters, <<b0>>) do
            {p, _} -> p
            :nomatch -> 0
          end

        code = position + 10
        # The nine digits after the letter: sex digit, seven serial digits, check digit.
        d = digits_of(binary_part(s, 1, 9))
        # Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
        # eight digits, and 1 to the check digit d[8].
        sum =
          div(code, 10) + rem(code, 10) * 9 + weighted_sum(d, [8, 7, 6, 5, 4, 3, 2, 1]) +
            Enum.at(d, 8)

        # The total must be a multiple of 10, else Checksum.
        if rem(sum, 10) == 0, do: :ok, else: {:error, :checksum}
      end
  end
end
# TESTS
test "covers worked cases" do
  expect("0123456789", :structure)
  expect("B123456789", :checksum)
end
