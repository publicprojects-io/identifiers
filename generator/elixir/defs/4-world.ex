# ==== al-jazair-al-raqm-al-tarifi-al-watani
defp validate_compact(s) do
  # Format only: eighteen digits. The control key is not checked because its algorithm is
  # not published.
  check_digits(s, [18])
end
# TESTS
test "covers worked cases" do
  expect("10900160123456001", :length)
end

# ==== al-kuwayt-al-raqm-al-madani
defp validate_compact(s) do
  # A Civil ID number is twelve digits.
  with :ok <- check_digits(s, [12]) do
    d = digits_of(s)
    first = Enum.at(d, 0)

    cond do
      # The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
      # is a Structure error.
      first not in 2..3 ->
        {:error, :structure}

      # Map 2 to 1900 and 3 to 2000.
      # Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
      not is_calendar_date(
        1700 + first * 100 + field(binary_part(s, 1, 2)),
        field(binary_part(s, 3, 2)),
        field(binary_part(s, 5, 2))
      ) ->
        {:error, :date}

      true ->
        # The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
        check = 11 - rem(weighted_sum(d, [2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]), 11)
        # A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
        # digit must equal it. Either failure is Checksum.
        if check < 10 and check == Enum.at(d, 11), do: :ok, else: {:error, :checksum}
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("29001150123", :length)
  expect("190011501239", :structure)
  expect("290013501239", :date)
  expect("290011501238", :checksum)
  expect("290011501247", :ok)
  expect("000000000027", :structure)
end

# ==== al-urdun-al-raqm-al-watani
defp validate_compact(s) do
  # Format only: ten digits. No check digit is applied because none is published.
  check_digits(s, [10])
end
# TESTS
test "covers worked cases" do
  expect("957101234", :length)
end

# ==== angola-bilhete-de-identidade
defp validate_compact(s) do
  cond do
    # Only digits and upper-case letters may appear once separators are removed.
    not is_upper_alnum(s) ->
      {:error, :characters}

    # Nine digits, two characters and three digits make fourteen.
    byte_size(s) != 14 ->
      {:error, :length}

    # Positions 0-8 and 11-13 are digits; positions 9-10 may be letters or digits (the law
    # calls them alphanumeric). A letter elsewhere is a Structure error.
    is_digits(binary_part(s, 0, 9)) and is_digits(binary_part(s, 11, 3)) ->
      :ok

    true ->
      {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("000000000LA00", :length)
  expect("00000000ALA000", :structure)
  expect("000000000LA00A", :structure)
  expect("12345678901000", :ok)
end

# ==== azerbaycan-ferdi-identifikasiya-nomresi
defp validate_compact(s) do
  cond do
    # Only digits and upper-case letters may appear.
    not is_upper_alnum(s) -> {:error, :characters}
    # A FIN is exactly seven characters.
    byte_size(s) != 7 -> {:error, :length}
    # The letter O is never issued, to avoid confusion with the digit 0: Structure.
    String.contains?(s, "O") -> {:error, :structure}
    true -> :ok
  end
end
# TESTS
test "covers worked cases" do
  expect("5VBK5V", :length)
  expect("5VBK5VO", :structure)
  expect("5VBK5V0", :ok)
end

# ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
defp validate_compact(s) do
  # A VOEN is ten digits.
  with :ok <- check_digits(s, [10]) do
    # The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    # The ninth digit is not checked because its algorithm is not published.
    if :binary.at(s, 9) in [?1, ?2], do: :ok, else: {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("140005742", :length)
  expect("1400057423", :structure)
  expect("1525855852", :ok)
end

# ==== bharat-ayushman-bharat-health-account-number
defp validate_compact(s) do
  # Format only: fourteen digits. No check digit is applied because none is published.
  check_digits(s, [14])
end
# TESTS
test "covers worked cases" do
  expect("1234567890123", :length)
end

# ==== bharat-permanent-account-number
defp validate_compact(s) do
  cond do
    # Only digits and upper-case letters may appear.
    not is_upper_alnum(s) ->
      {:error, :characters}

    # A PAN is exactly ten characters.
    byte_size(s) != 10 ->
      {:error, :length}

    # Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    not (is_upper(binary_part(s, 0, 5)) and is_digits(binary_part(s, 5, 4)) and
             is_upper(binary_part(s, 9, 1))) ->
      {:error, :structure}

    # Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    # Either failure is Structure. The check letter is not checked.
    :binary.at(s, 3) in ~c"ABCFGHJLPT" and field(binary_part(s, 5, 4)) != 0 ->
      :ok

    true ->
      {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("ABCPE1234", :length)
  expect("ABCPE12345", :structure)
  expect("ABCXE1234F", :structure)
  expect("ABCPE0000F", :structure)
  expect("ABCCE1234F", :ok)
end

# ==== kenya-kra-personal-identification-number
defp validate_compact(s) do
  cond do
    # Only digits and upper-case letters may appear.
    not is_upper_alnum(s) ->
      {:error, :characters}

    # A KRA PIN is exactly eleven characters.
    byte_size(s) != 11 ->
      {:error, :length}

    # Position 0 is A (individual) or P (entity), positions 1-9 digits and position 10 a
    # letter; anything else is Structure.
    :binary.at(s, 0) in [?A, ?P] and is_digits(binary_part(s, 1, 9)) and
        :binary.at(s, 10) in ?A..?Z ->
      :ok

    true ->
      {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("A12345678Z", :length)
  expect("B123456789Z", :structure)
  expect("A1234567890", :structure)
  expect("P051234567Q", :ok)
end

# ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
defp validate_compact(s) do
  # A personal identification number (PIN) is fourteen digits.
  with :ok <- check_digits(s, [14]) do
    cond do
      # The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
      # Structure.
      :binary.at(s, 0) not in [?1, ?2] ->
        {:error, :structure}

      # Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
      # digit is not checked because its algorithm is not published.
      is_calendar_date(
        field(binary_part(s, 5, 4)),
        field(binary_part(s, 3, 2)),
        field(binary_part(s, 1, 2))
      ) ->
        :ok

      true ->
        {:error, :date}
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("2150119901001", :length)
  expect("01501199010012", :structure)
  expect("23002199010012", :date)
  expect("12902200050011", :ok)
end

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

# ==== mocambique-numero-unico-de-identificacao-tributaria
defp validate_compact(s) do
  # A NUIT is nine digits.
  with :ok <- check_digits(s, [9]) do
    d = digits_of(s)
    # The first eight digits weighted 8 9 4 5 6 7 8 9, modulo 11.
    remainder = rem(weighted_sum(d, [8, 9, 4, 5, 6, 7, 8, 9]), 11)
    # A remainder of 10 is written as 1; otherwise the remainder is the check digit. The ninth
    # digit must equal it, else Checksum.
    check = if remainder == 10, do: 1, else: remainder
    if check == Enum.at(d, 8), do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "covers worked cases" do
  expect("12345678", :length)
  expect("123456784", :checksum)
  expect("401626638", :ok)
  expect("100000131", :ok)
  expect("100000130", :checksum)
end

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

# ==== pilipinas-philsys-card-number
defp validate_compact(s) do
  # Format only: sixteen digits. No check digit is applied because none is published.
  check_digits(s, [16])
end
# TESTS
test "covers worked cases" do
  expect("123456789012", :length)
end

# ==== qatar-al-raqm-al-shakhsi
defp validate_compact(s) do
  # A QID is eleven digits.
  with :ok <- check_digits(s, [11]) do
    # The first digit is the century of birth: 2 or 3; anything else is Structure.
    if :binary.at(s, 0) in [?2, ?3], do: :ok, else: {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("2856341234", :length)
  expect("18563412345", :structure)
end

# ==== sakartvelo-piradi-nomeri
defp validate_compact(s) do
  # Format only: eleven digits. The check digit (position 2) is not checked because its
  # formula is not published.
  check_digits(s, [11])
end
# TESTS
test "covers worked cases" do
  expect("0100101234", :length)
end

# ==== senegal-carte-d-identite-biometrique-cedeao
defp validate_compact(s) do
  # A card number is seventeen digits.
  with :ok <- check_digits(s, [17]) do
    cond do
      # The first digit is the sex: 1 male, 2 female; anything else is Structure.
      :binary.at(s, 0) not in [?1, ?2] ->
        {:error, :structure}

      # Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
      is_calendar_date(
        field(binary_part(s, 3, 4)),
        field(binary_part(s, 7, 2)),
        field(binary_part(s, 9, 2))
      ) ->
        :ok

      true ->
        {:error, :date}
    end
  end
end
# TESTS
test "covers worked cases" do
  expect("1011980011512345", :length)
  expect("30119800115123456", :structure)
  expect("10119800230123456", :date)
  expect("21420000229000011", :ok)
end

# ==== senegal-numero-d-identification-national
defp validate_compact(s) do
  # Thirteen digits, or fourteen with the differentiation index.
  with :ok <- check_digits(s, [13, 14]) do
    # The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if :binary.at(s, 0) in [?1, ?2], do: :ok, else: {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("123419850123", :length)
  expect("3234198501234", :structure)
  expect("22341985012341", :ok)
end

# ==== uganda-national-identification-number
defp validate_compact(s) do
  cond do
    # Only digits and upper-case letters may appear.
    not is_upper_alnum(s) ->
      {:error, :characters}

    # A NIN is exactly fourteen characters.
    byte_size(s) != 14 ->
      {:error, :length}

    # Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    # is Structure.
    is_upper(binary_part(s, 0, 2)) and is_digits(binary_part(s, 2, 8)) ->
      :ok

    true ->
      {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("CM90123456ABC", :length)
  expect("C190123456ABCD", :structure)
  expect("CM9012345AABCD", :structure)
  expect("CF85012345678X", :ok)
end

# ==== zambia-national-registration-card-number
defp validate_compact(s) do
  # A National Registration Card number is nine digits once the slashes are removed.
  with :ok <- check_digits(s, [9]) do
    # The last digit is the citizenship category, 1 to 3; anything else is Structure.
    if :binary.at(s, 8) in ?1..?3, do: :ok, else: {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("12345678", :length)
  expect("123456/78/4", :structure)
  expect("479974/11/3", :ok)
end

# ==== zimbabwe-national-registration-number
defp validate_compact(s) do
  # The check letters in order of remainder, 0 to 22.
  letters = "ZABCDEFGHJKLMNPQRSTVWXY"

  cond do
    # Only digits and upper-case letters may appear once separators are removed.
    not is_upper_alnum(s) ->
      {:error, :characters}

    # Two office digits, six or seven serial digits, one letter and two district digits.
    byte_size(s) not in 11..12 ->
      {:error, :length}

    true ->
      n = byte_size(s)
      letter = :binary.at(s, n - 3)

      cond do
        # Everything but the third-last character is digits and that character is a letter,
        # else Structure.
        not (is_digits(binary_part(s, 0, n - 3)) and letter in ?A..?Z and
                 is_digits(binary_part(s, n - 2, 2))) ->
          {:error, :structure}

        # The office code and serial as one number, modulo 23, indexes the letter table; a
        # different letter is Checksum.
        :binary.at(letters, modulo(binary_part(s, 0, n - 3), 23)) == letter ->
          :ok

        true ->
          {:error, :checksum}
      end
  end
end
# TESTS
test "covers worked cases" do
  expect("63123456B7", :length)
  expect("63123456778", :structure)
  expect("63-123456C78", :checksum)
  expect("70-128273H70", :ok)
  expect("70-1282730L70", :ok)
  expect("08-123456S08", :ok)
end
