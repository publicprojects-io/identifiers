# ==== canada-social-insurance-number
defp validate_compact(s) do
  # A SIN is exactly nine digits; anything else is Characters or Length.
  with :ok <- check_digits(s, [9]) do
    # The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    # nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    if luhn_valid(s), do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "checks luhn digit" do
  expect("046 454 286", :ok)
  expect("046 454 287", :checksum)
end

# ==== australia-tax-file-number
defp validate_compact(s) do
  # Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
  with :ok <- check_digits(s, [9]) do
    # The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    # position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    # total must be a multiple of 11. Otherwise the number is reported as Checksum.
    if rem(weighted_sum(digits_of(s), [1, 4, 3, 7, 5, 8, 6, 9, 10]), 11) == 0 do
      :ok
    else
      {:error, :checksum}
    end
  end
end
# TESTS
test "checks nine digit weights" do
  expect("123 456 782", :ok)
  expect("123 456 78", :length)
  expect("123 456 783", :checksum)
end

# ==== bharat-aadhaar
defp validate_compact(s) do
  # An Aadhaar number is always twelve digits.
  with :ok <- check_digits(s, [12]) do
    cond do
      # UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
      # issued, so it is reported as Structure.
      String.starts_with?(s, "0") or String.starts_with?(s, "1") ->
        {:error, :structure}

      # The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
      # every swap of adjacent digits. A failure is reported as Checksum.
      verhoeff_valid(s) ->
        :ok

      true ->
        {:error, :checksum}
    end
  end
end
# TESTS
test "rejects a leading one and a wrong check" do
  # A leading 1 is never issued, so the structure rule fires before the checksum is computed.
  expect("1341 2341 2346", :structure)
  # The example number with its last digit changed fails the Verhoeff check.
  expect("2341 2341 2345", :checksum)
end

# ==== chile-rol-unico-nacional
defp validate_compact(s) do
  n = byte_size(s)
  # Character set: every character but the last is a digit (the RUT body), and the last is
  # the check character, a digit or the letter K standing for the value 10.
  shape =
    n > 0 and
      Enum.all?(:binary.bin_to_list(binary_part(s, 0, n - 1)), &(&1 in ?0..?9)) and
      (:binary.at(s, n - 1) in ?0..?9 or :binary.at(s, n - 1) == ?K)

  cond do
    # Any other character (a lower-case k included) is reported as Characters.
    not shape ->
      {:error, :characters}

    # The body has one to eight digits, so with the check character the length is 2 to 9.
    n < 2 or n > 9 ->
      {:error, :length}

    true ->
      # Modulo 11 checksum: walk the body from its rightmost digit leftwards with the weights
      # 2 3 4 5 6 7, starting again at 2 after 7 (i % 6 cycles through the six weights).
      sum =
        digits_of(binary_part(s, 0, n - 1))
        |> Enum.reverse()
        |> Enum.with_index()
        |> Enum.map(fn {d, i} -> d * (2 + rem(i, 6)) end)
        |> Enum.sum()

      # The check value is 11 minus the remainder. Two values do not fit in one digit: 11 (a
      # remainder of 0) is written 0, and 10 is written K; 1 to 9 are written as that digit.
      expected =
        case 11 - rem(sum, 11) do
          11 -> ?0
          10 -> ?K
          v -> ?0 + v
        end

      # The computed character must equal the last character as given, else Checksum.
      if expected == :binary.at(s, n - 1), do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "checks short body and k or zero check" do
  expect("1-9", :ok)
  expect("100008-K", :ok)
  expect("100002-0", :ok)
  expect("100008-k", :characters)
  expect("12.345.678-0", :checksum)
end

# ==== uruguay-cedula-de-identidad
defp validate_compact(s) do
  # Older cédulas have six body digits and newer ones seven; with the check digit that is
  # seven or eight digits in all.
  with :ok <- check_digits(s, [7, 8]) do
    n = byte_size(s)
    # The body is everything but the last (check) digit.
    body = digits_of(binary_part(s, 0, n - 1))
    # A six-digit body is left-padded with a zero so that it lines up with the seven weights.
    body = List.duplicate(0, max(0, 7 - length(body))) ++ body
    # The check digit is 10 minus the weighted sum (weights 2 9 8 7 6 3 4) modulo 10; the outer
    # % 10 turns a result of 10 into 0.
    check = rem(10 - rem(weighted_sum(body, [2, 9, 8, 7, 6, 3, 4]), 10), 10)
    # Compare with the last digit as given; a mismatch is Checksum.
    if check == number(binary_part(s, n - 1, 1)), do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "checks six and seven digit bodies" do
  expect("1.234.567-2", :ok)
  expect("123.456-1", :ok)
  expect("123.456-2", :checksum)
end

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

# ==== south-africa-identity-number
defp validate_compact(s) do
  # A South African ID number is thirteen digits.
  with :ok <- check_digits(s, [13]) do
    cond do
      # Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
      # is not encoded, so 29 February is allowed in any year; an impossible day is Date.
      not is_month_day(field(binary_part(s, 2, 2)), field(binary_part(s, 4, 2))) ->
        {:error, :date}

      # Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
      # Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
      :binary.at(s, 10) not in [?0, ?1] ->
        {:error, :structure}

      # Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
      # check over the whole number; failure is Checksum.
      luhn_valid(s) ->
        :ok

      true ->
        {:error, :checksum}
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("8001015009287", :structure)
end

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

# ==== nihon-kojin-bango
defp validate_compact(s) do
  # An Individual Number (My Number) is twelve digits.
  with :ok <- check_digits(s, [12]) do
    # The first eleven digits, read from the right (the digit next to the check first), are
    # weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    sum =
      binary_part(s, 0, 11)
      |> digits_of()
      |> Enum.reverse()
      |> weighted_sum([2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6])

    remainder = rem(sum, 11)
    # Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    check = if remainder <= 1, do: 0, else: 11 - remainder
    # The twelfth digit must equal the computed check, else Checksum.
    if check == number(binary_part(s, 11, 1)), do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "checks remainders zero and one" do
  expect("1234 5678 9018", :ok)
  expect("100000000080", :ok)
  expect("100000000030", :ok)
  expect("1234 5678 9019", :checksum)
end

# ==== zhongguo-jumin-shenfenzheng-haoma
defp validate_compact(s) do
  n = byte_size(s)
  # Character set: all digits, except that the last character (the check) may be X, which
  # stands for the value 10. Lower-case x or any other character is Characters.
  shape =
    n > 0 and
      Enum.all?(:binary.bin_to_list(binary_part(s, 0, n - 1)), &(&1 in ?0..?9)) and
      (:binary.at(s, n - 1) in ?0..?9 or :binary.at(s, n - 1) == ?X)

  cond do
    not shape ->
      {:error, :characters}

    # Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    n != 18 ->
      {:error, :length}

    # Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    # full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    # exactly; a date that does not exist is Date.
    not is_calendar_date(
      field(binary_part(s, 6, 4)),
      field(binary_part(s, 10, 2)),
      field(binary_part(s, 12, 2))
    ) ->
      {:error, :date}

    true ->
      # Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
      # MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
      weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]
      # The weighted sum modulo 11 selects the check character.
      index = rem(weighted_sum(digits_of(binary_part(s, 0, 17)), weights), 11)
      # Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
      # down to 2. The selected character must equal the 18th, else Checksum.
      if :binary.at("10X98765432", index) == :binary.at(s, 17),
        do: :ok,
        else: {:error, :checksum}
  end
end

defp compact_unchecked(value) do
  # The number has no separators to strip, so the value is used exactly as given.
  value
end
# TESTS
test "covers worked cases" do
  expect("01010519491231002X", :checksum)
end

test "checks check x and leap years" do
  expect("11010519491231002X", :ok)
  expect("110105200002290021", :ok)
  expect("11010519000229002X", :date)
  expect("11010519491231002x", :characters)
  expect("110105491231002", :length)
end

# ==== yisrael-teudat-zehut
defp validate_compact(s) do
  # The full nine-digit form, including leading zeros, is required.
  with :ok <- check_digits(s, [9]) do
    # A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    total =
      digits_of(s)
      |> Enum.with_index()
      |> Enum.map(fn {v, i} ->
        # Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        product = v * if(rem(i, 2) == 0, do: 1, else: 2)
        # A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        if product > 9, do: product - 9, else: product
      end)
      |> Enum.sum()

    # The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    if rem(total, 10) == 0, do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "checks nine digits and luhn" do
  expect("000000018", :ok)
  expect("18", :length)
  expect("000000019", :checksum)
end

# ==== iran-kod-e-melli
defp validate_compact(s) do
  # A national code is ten digits (the first three identify the issuing office).
  with :ok <- check_digits(s, [10]) do
    first = :binary.at(s, 0)
    # Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    # common placeholder input, so ten identical digits are rejected as Structure.
    if Enum.all?(:binary.bin_to_list(s), &(&1 == first)) do
      {:error, :structure}
    else
      d = digits_of(s)
      # The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
      remainder = rem(weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]), 11)
      # A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
      check = if remainder < 2, do: remainder, else: 11 - remainder
      # The tenth digit must equal the computed check, else Checksum.
      if check == Enum.at(d, 9), do: :ok, else: {:error, :checksum}
    end
  end
end
# TESTS
test "checks repeated digits and low remainders" do
  expect("0499370899", :ok)
  expect("0499370090", :ok)
  expect("0499370041", :ok)
  expect("1111111111", :structure)
  expect("0499370890", :checksum)
end

# ==== al-imarat-raqm-al-huwiyah
defp validate_compact(s) do
  # An Emirates ID number is fifteen digits: 784, a four-digit year, seven digits and a check.
  with :ok <- check_digits(s, [15]) do
    cond do
      # 784 is the ISO 3166-1 numeric code of the United Arab Emirates; every number starts with
      # it, so any other prefix is Structure.
      not String.starts_with?(s, "784") -> {:error, :structure}
      # The fifteenth digit is a Luhn check over the whole number; failure is Checksum.
      luhn_valid(s) -> :ok
      true -> {:error, :checksum}
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("084198012345678", :structure)
  expect("784098012345678", :checksum)
end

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

# ==== prathet-thai-lek-prajam-tua-prachachon
defp validate_compact(s) do
  # A Thai national ID number is thirteen digits (the first gives the person's category).
  with :ok <- check_digits(s, [13]) do
    d = digits_of(s)
    # The first twelve digits are weighted 13 down to 2 from the left.
    sum = weighted_sum(d, [13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2])
    # The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
    # It must equal the thirteenth digit, else Checksum.
    if rem(11 - rem(sum, 11), 10) == Enum.at(d, 12), do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "covers worked cases" do
  expect("0101700203514", :checksum)
end

# ==== australia-individual-healthcare-identifier
defp validate_compact(s) do
  # An IHI is sixteen digits, in the same format as a card number.
  with :ok <- check_digits(s, [16]) do
    cond do
      # 80036 is the Australian healthcare issuer prefix and the following 0 marks an
      # individual (providers and organisations use 1 and 2); any other start is Structure.
      not String.starts_with?(s, "800360") -> {:error, :structure}
      # The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
      luhn_valid(s) -> :ok
      true -> {:error, :checksum}
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("800360876543210", :length)
  expect("0003608765432109", :structure)
  expect("8003600765432109", :checksum)
end

# ==== united-states-social-security-number
defp validate_compact(s) do
  # An SSN is nine digits.
  with :ok <- check_digits(s, [9]) do
    # Digits 1-3 are the area number.
    area = field(binary_part(s, 0, 3))
    # The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    # (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    # Structure; there is no checksum, so nothing else can be verified.
    if area == 0 or area == 666 or area >= 900 or binary_part(s, 3, 2) == "00" or
         binary_part(s, 5, 4) == "0000" do
      {:error, :structure}
    else
      :ok
    end
  end
end
# TESTS
test "checks excluded area group and serial" do
  expect("123-45-6789", :ok)
  expect("000-45-6789", :structure)
  expect("666-45-6789", :structure)
  expect("900-45-6789", :structure)
  expect("123-00-6789", :structure)
  expect("123-45-0000", :structure)
end

# ==== qazaqstan-zheke-saikestendiru-nomiri
defp validate_compact(s) do
  # An IIN is twelve digits.
  with :ok <- check_digits(s, [12]) do
    d = digits_of(s)
    d6 = Enum.at(d, 6)
    # Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else Structure.
    if d6 < 1 or d6 > 6 do
      {:error, :structure}
    else
      # Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
      century = 1800 + div(d6 - 1, 2) * 100
      # Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
      # date, leap years included, can be checked; an impossible date is Date.
      if not is_calendar_date(
           century + field(binary_part(s, 0, 2)),
           field(binary_part(s, 2, 2)),
           field(binary_part(s, 4, 2))
         ) do
        {:error, :date}
      else
        # First pass: the first eleven digits weighted 1 to 11, modulo 11.
        check = rem(weighted_sum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]), 11)
        # A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
        # (3 to 11, then 1, 2).
        check =
          if check == 10,
            do: rem(weighted_sum(d, [3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2]), 11),
            else: check

        # If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
        # the check. Either failure is Checksum.
        if check != 10 and check == Enum.at(d, 11), do: :ok, else: {:error, :checksum}
      end
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("050101300016", :checksum)
end

# ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
defp validate_compact(s) do
  # The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
  # 31 December 1899 (the birth date), but that is not checked here.
  with :ok <- check_digits(s, [10]) do
    # Signed integers, because the first weight is negative (Elixir integers already are).
    d = digits_of(s)
    # The first nine digits weighted -1 5 7 9 4 6 10 5 7 (zip stops after nine weights).
    sum = weighted_sum(d, [-1, 5, 7, 9, 4, 6, 10, 5, 7])
    # Integer.mod (Rust rem_euclid) keeps the remainder in 0 to 10 even for a negative sum; then
    # modulo 10 turns 10 into 0. The result must equal the tenth digit, else Checksum.
    if rem(Integer.mod(sum, 11), 10) == Enum.at(d, 9), do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "covers worked cases" do
  expect("300632185", :length)
  expect("0006321856", :checksum)
end

# ==== as-saudiyah-raqm-al-huwiyah-al-wataniyah
defp validate_compact(s) do
  # Both the national ID and the iqama are ten digits.
  with :ok <- check_digits(s, [10]) do
    cond do
      # The first digit is the holder type: 1 for a Saudi citizen, 2 for a resident. Other
      # leading digits are not issued, so they are Structure.
      not String.starts_with?(s, "1") and not String.starts_with?(s, "2") ->
        {:error, :structure}

      # The tenth digit is a Luhn check over the whole number; failure is Checksum.
      luhn_valid(s) ->
        :ok

      true ->
        {:error, :checksum}
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("0000000008", :structure)
  expect("2000000008", :checksum)
end

# ==== malaysia-kad-pengenalan
defp validate_compact(s) do
  # A MyKad number is twelve digits.
  with :ok <- check_digits(s, [12]) do
    # Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    # February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    # digit odd for men) are not checked. An impossible date is Date.
    if is_month_day(field(binary_part(s, 2, 2)), field(binary_part(s, 4, 2))),
      do: :ok,
      else: {:error, :date}
  end
end
# TESTS
test "checks month day and leap day" do
  expect("800101-14-5678", :ok)
  expect("990229-14-5678", :ok)
  expect("800230-14-5678", :date)
end

# ==== indonesia-nomor-induk-kependudukan
defp validate_compact(s) do
  # A NIK is sixteen digits.
  with :ok <- check_digits(s, [16]) do
    # Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    # No province is numbered 00, so that start is Structure.
    if String.starts_with?(s, "00") do
      {:error, :structure}
    else
      # Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
      day = field(binary_part(s, 6, 2))
      day = if day > 40, do: day - 40, else: day
      # Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
      # must be possible in some year, else Date.
      if is_month_day(field(binary_part(s, 8, 2)), day), do: :ok, else: {:error, :date}
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("0071014501800001", :structure)
end
