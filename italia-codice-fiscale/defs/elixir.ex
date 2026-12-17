# ==== italia-codice-fiscale
# Omocodia: when two people would get the same code, digits are replaced (from the right)
# by these letters, L standing for 0, M for 1, ... V for 9.
@omocodia ~c"LMNPQRSTUV"
# Month letters: A January, B February, C March, D April, E May, H June, L July,
# M August, P September, R October, S November, T December.
@months ~c"ABCDEHLMPRST"
# Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
# value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
# letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
# fixed by the decree that defines the code. Even positions use the plain value.
@odd {1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25,
      24, 23}
defp validate_compact(s) do
  cond do
    # Only digits and upper-case letters may appear (else Characters).
    not is_upper_alnum(s) ->
      {:error, :characters}

    # Always sixteen characters (else Length).
    byte_size(s) != 16 ->
      {:error, :length}

    true ->
      b = List.to_tuple(:binary.bin_to_list(s))
      upper = fn c -> c in ?A..?Z end
      # A "numeric" position holds a digit or, after omocodia, its replacement letter.
      numeric = fn c -> c in ?0..?9 or c in @omocodia end
      # Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
      # 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
      # A letter where a number belongs, or vice versa, is a Structure error.
      shape =
        Enum.all?(0..5, &upper.(elem(b, &1))) and numeric.(elem(b, 6)) and
          numeric.(elem(b, 7)) and upper.(elem(b, 8)) and numeric.(elem(b, 9)) and
          numeric.(elem(b, 10)) and upper.(elem(b, 11)) and
          Enum.all?(12..14, &numeric.(elem(b, &1))) and upper.(elem(b, 15))

      if not shape do
        {:error, :structure}
      else
        # Read a numeric position back as its digit, undoing any omocodia replacement. The
        # position is always below 10, so the fallback to 0 is never used.
        digit = fn c ->
          case Enum.find_index(@omocodia, &(&1 == c)) do
            nil -> c - ?0
            i -> i
          end
        end

        # Position 9 must be one of the twelve month letters; any other letter is Date.
        month = Enum.find_index(@months, &(&1 == elem(b, 8)))
        # Positions 10-11 are the day of birth.
        day = digit.(elem(b, 9)) * 10 + digit.(elem(b, 10))
        # Women have 40 added to the day (41-71); remove it to get the real day.
        day = if day > 40, do: day - 40, else: day

        cond do
          month == nil ->
            {:error, :date}

          # The year in positions 7-8 has no century, so the month (index + 1) and day only
          # need to exist in some year, 29 February included (else Date).
          not is_month_day(month + 1, day) ->
            {:error, :date}

          true ->
            # Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
            # through the ODD table and even positions (index 1, 3, ...) at their plain value.
            # The check is computed on the characters as written, omocodia letters included.
            sum =
              Enum.sum(
                for i <- 0..14 do
                  c = elem(b, i)
                  # A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
                  value = if c in ?0..?9, do: c - ?0, else: c - ?A
                  if rem(i, 2) == 0, do: elem(@odd, value), else: value
                end
              )

            # The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
            if elem(b, 15) - ?A == rem(sum, 26), do: :ok, else: {:error, :checksum}
        end
      end
  end
end

defp compact_unchecked(value) do
  # Only spaces are removed; letters are not re-cased, so lower case is reported later.
  :binary.replace(value, " ", "", [:global])
end
# TESTS
test "covers worked cases" do
  expect("RSSMRA62B25E205I", :ok)
  expect("RSSMRA62B25E205Y", :checksum)
end

test "checks female day and omocodia" do
  expect("RSSMRA85T50A562W", :ok)
  expect("RSSMRA85T10A56NH", :ok)
  expect("RSSMRA85G10A562S", :date)
  expect("RSSMRA85B70A562S", :date)
  expect("RSSMRA85T101562S", :structure)
end
