# ==== mexico-clave-unica-de-registro-de-poblacion
defp validate_compact(s) do
  cond do
    # Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
    # else (lower case, spaces, punctuation) is Characters.
    s == "" or
        not Enum.all?(String.codepoints(s), fn c ->
          c == "Ñ" or match?(<<b>> when b in ?0..?9 or b in ?A..?Z, c)
        end) ->
      {:error, :characters}

    # Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
    length(String.codepoints(s)) != 18 ->
      {:error, :length}

    # RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
    # real CURP is plain ASCII; a Ñ is reported as Structure. This also makes byte indexing safe.
    not Enum.all?(:binary.bin_to_list(s), &(&1 < 128)) ->
      {:error, :structure}

    true ->
      b10 = :binary.at(s, 10)
      b17 = :binary.at(s, 17)
      # Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
      # 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
      # consonants of the names (five letters together), 17 a digit or letter that tells apart
      # people with the same data (and marks the century), 18 the check digit.
      shape =
        is_upper(binary_part(s, 0, 4)) and
          is_digits(binary_part(s, 4, 6)) and
          b10 in [?H, ?M, ?X] and
          is_upper(binary_part(s, 11, 5)) and
          is_upper_alnum(binary_part(s, 16, 1)) and
          b17 in ?0..?9

      cond do
        # A character of the right kind in the wrong place is Structure.
        not shape ->
          {:error, :structure}

        # Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
        # here, so 29 February is accepted for any year; an impossible day is Date.
        not is_month_day(field(binary_part(s, 6, 2)), field(binary_part(s, 8, 2))) ->
          {:error, :date}

        true ->
          # Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
          # 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
          value = fn
            c when c in ?0..?9 -> c - ?0
            c when c in ?A..?N -> c - ?A + 10
            c -> c - ?A + 11
          end

          # The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
          sum =
            binary_part(s, 0, 17)
            |> :binary.bin_to_list()
            |> Enum.with_index()
            |> Enum.map(fn {c, i} -> value.(c) * (18 - i) end)
            |> Enum.sum()

          # The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
          if rem(10 - rem(sum, 10), 10) == b17 - ?0, do: :ok, else: {:error, :checksum}
      end
  end
end

defp compact_unchecked(value) do
  # A CURP has no separators to strip, so the value is used exactly as given.
  value
end
# TESTS
test "covers worked cases" do
  expect("GODE561231HDFRRN0", :length)
  expect("0ODE561231HDFRRN00", :structure)
  expect("GODE560231HDFRRN00", :date)
  expect("AODE561231HDFRRN00", :checksum)
end

test "checks sex letter and enye" do
  expect("GODE560229XDFRRN04", :ok)
  expect("GODE561231\u00d1DFRRN00", :structure)
  expect("GODE561231ZDFRRN00", :structure)
end
