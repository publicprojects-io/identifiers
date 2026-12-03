# ==== aotearoa-national-health-index
defp validate_compact(s) do
  # The NHI alphabet: the 24 letters A to Z without I and O (too easily read as 1 and 0).
  # A letter's position in this table, plus one, is its value in the checksum (A=1, Z=24).
  letters = ~c"ABCDEFGHJKLMNPQRSTUVWXYZ"
  # True when the byte is one of the 24 NHI letters (so I and O are rejected).
  letter = fn c -> c in letters end

  cond do
    # Anything other than digits and upper-case letters is a Characters error.
    not is_upper_alnum(s) ->
      {:error, :characters}

    # Both formats are exactly seven characters long; anything else is a Length error.
    byte_size(s) != 7 ->
      {:error, :length}

    # Both formats share the prefix: three NHI letters (0-2) then two digits (3-4). A wrong
    # character class here, or an I or O, is a Structure error.
    not (Enum.all?(:binary.bin_to_list(binary_part(s, 0, 3)), letter) and
             is_digits(binary_part(s, 3, 2))) ->
      {:error, :structure}

    # New format AAANNAX: positions 5 and 6 are letters. Its Modulus-23 check letter mapping
    # is unconfirmed, so the shape alone is accepted and no check is applied.
    letter.(:binary.at(s, 5)) and letter.(:binary.at(s, 6)) ->
      :ok

    # Otherwise this must be the original format AAANNNC: positions 5 (digit) and 6 (check
    # digit) are digits. A mix such as one letter and one digit fits neither format.
    not is_digits(binary_part(s, 5, 2)) ->
      {:error, :structure}

    true ->
      # Value of one character: a letter is its 1-based position in LETTERS, a digit its face
      # value. Only letters and digits can reach here, so the fallback 0 is never used.
      value = fn c ->
        case Enum.find_index(letters, &(&1 == c)) do
          nil -> c - ?0
          i -> i + 1
        end
      end

      # Values of the six payload characters (positions 0-5), weighted 7 6 5 4 3 2, mod 11.
      values = for <<c <- binary_part(s, 0, 6)>>, do: value.(c)
      remainder = rem(weighted_sum(values, [7, 6, 5, 4, 3, 2]), 11)

      cond do
        # A remainder of 0 would need a check of 11, which cannot be written; such numbers are
        # never issued, so this is reported as a Checksum error.
        remainder == 0 -> {:error, :checksum}
        # The check digit is 11 minus the remainder, with 10 written as 0 (hence the rem by 10);
        # it must equal the last digit, else a Checksum error.
        rem(11 - remainder, 10) == :binary.at(s, 6) - ?0 -> :ok
        true -> {:error, :checksum}
      end
  end
end
# TESTS
test "checks the original format" do
  # A valid original-format number whose check digit matches.
  expect("ZZZ0024", :ok)
  # Another valid number with ordinary letters, from the published test range.
  expect("ABC1235", :ok)
  # The same payload as a valid number with a wrong final digit fails the check.
  expect("ZZZ0017", :checksum)
  # The letter I is not in the NHI alphabet, so the shape is wrong.
  expect("ZZI0016", :structure)
  # Lower-case letters are not accepted.
  expect("zzz0016", :characters)
end

test "accepts the new format shape" do
  # AAANNAX: the new format is accepted on shape alone.
  expect("ABC12DV", :ok)
  # A letter then a digit at the end fits neither format.
  expect("ABC12D1", :structure)
  # The letter O is excluded from the alphabet in the new format too.
  expect("ABC12OV", :structure)
end

test "covers worked cases" do
  expect("ZZZ001", :length)
end

# ==== brasil-cartao-nacional-de-saude
defp validate_compact(s) do
  # Digits only (else Characters) and exactly fifteen of them (else Length).
  with :ok <- check_digits(s, [15]) do
    cond do
      # The first digit tells the card type: 1 or 2 for a definitive card, 7, 8 or 9 for a
      # provisional one. Any other leading digit is not issued, so it is a Structure error.
      :binary.at(s, 0) not in [?1, ?2, ?7, ?8, ?9] ->
        {:error, :structure}

      true ->
        # Weights 15, 14, ..., 1 for positions 0 to 14; the check digit is folded into the sum.
        weights = [15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1]
        # A valid CNS makes the weighted sum divisible by 11; otherwise a Checksum error.
        if rem(weighted_sum(digits_of(s), weights), 11) == 0,
          do: :ok,
          else: {:error, :checksum}
    end
  end
end
# TESTS
test "checks the weighted sum" do
  # Changing the last digit of a valid number breaks the multiple-of-11 sum.
  expect("700000000000006", :checksum)
  # A leading 3 is not a card type that is issued.
  expect("300000000000005", :structure)
end

test "covers worked cases" do
  expect("70000000000000", :length)
end

# ==== cesko-cestovni-pas
defp validate_compact(s) do
  # Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
  # applied because none is published.
  check_digits(s, [8, 9])
end
# TESTS
test "covers worked cases" do
  expect("1234567", :length)
end

# ==== kypros-national-passport-number
defp validate_compact(s) do
  # Only digits and upper-case letters may appear; anything else is a Characters error.
  if not is_upper_alnum(s) do
    {:error, :characters}
  else
    # The series letter fixes the expected length: E (pre-2010) is 7 characters, K
    # (biometric) is 9. Any other first character is not a known series: Structure.
    ok =
      case :binary.at(s, 0) do
        ?E -> byte_size(s) == 7
        ?K -> byte_size(s) == 9
        _ -> :structure
      end

    cond do
      ok == :structure ->
        {:error, :structure}

      # A known series letter with the other series' length (or any other length) is Length.
      not ok ->
        {:error, :length}

      # Everything after the series letter must be digits. No check digit is applied because
      # none is published.
      is_digits(binary_part(s, 1, byte_size(s) - 1)) ->
        :ok

      true ->
        {:error, :structure}
    end
  end
end
# TESTS
test "accepts both generations" do
  # An older E-series passport number of seven characters.
  expect("E123456", :ok)
  # An E-series number with the K-series length is rejected on length.
  expect("E12345678", :length)
  # X is not a passport series letter.
  expect("X1234567", :structure)
end

# ==== ellada-dematerialised-securities-system
defp validate_compact(s) do
  # Format only: ten digits. No check digit is applied because none is published.
  check_digits(s, [10])
end
# TESTS
test "covers worked cases" do
  expect("123456789", :length)
end

# ==== espana-tarjeta-sanitaria-individual
defp validate_compact(s) do
  cond do
    # Regional layouts differ, so only the character set is common: digits and upper-case
    # letters, else a Characters error.
    not is_upper_alnum(s) -> {:error, :characters}
    # Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    # digit is applied because no common one is published.
    byte_size(s) in 8..16 -> :ok
    true -> {:error, :length}
  end
end
# TESTS
test "covers worked cases" do
  expect("00000000000000000000", :length)
end

# ==== eire-individual-health-identifier
defp validate_compact(s) do
  # Format only: ten digits. No check digit is applied because the HSE publishes none.
  check_digits(s, [10])
end
# TESTS
test "covers worked cases" do
  expect("123456789", :length)
end

# ==== liechtenstein-national-identity-card-number
defp validate_compact(s) do
  # Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
  # The error reported is the one from the 2+9 attempt. No check digit is published.
  case letters_then_digits(s, 2, 8) do
    :ok -> :ok
    _ -> letters_then_digits(s, 2, 9)
  end
end

# Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
# a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
# `Length`, and letters and digits in the wrong places are `Structure`.
defp letters_then_digits(s, letters, digits) do
  cond do
    # Reject anything outside digits and upper-case letters first.
    not is_upper_alnum(s) ->
      {:error, :characters}

    # The total length is fixed by the layout.
    byte_size(s) != letters + digits ->
      {:error, :length}

    # The prefix must be all letters and the rest all digits.
    is_upper(binary_part(s, 0, letters)) and is_digits(binary_part(s, letters, digits)) ->
      :ok

    true ->
      {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("ID0221435860", :length)
  expect("0D022143586", :structure)
end

# ==== liechtenstein-passport-number
defp validate_compact(s) do
  # Format only: one letter then five digits. No check digit is applied because none is
  # published.
  letters_then_digits(s, 1, 5)
end

# Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
# a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
# `Length`, and letters and digits in the wrong places are `Structure`.
defp letters_then_digits(s, letters, digits) do
  cond do
    # Reject anything outside digits and upper-case letters first.
    not is_upper_alnum(s) ->
      {:error, :characters}

    # The total length is fixed by the layout.
    byte_size(s) != letters + digits ->
      {:error, :length}

    # The prefix must be all letters and the rest all digits.
    is_upper(binary_part(s, 0, letters)) and is_digits(binary_part(s, letters, digits)) ->
      :ok

    true ->
      {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("R0053", :length)
  expect("000536", :structure)
end

# ==== portugal-passaporte
defp validate_compact(s) do
  # Format only: one letter then six digits. No check digit is applied because none is
  # published.
  letters_then_digits(s, 1, 6)
end

# Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
# a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
# `Length`, and letters and digits in the wrong places are `Structure`.
defp letters_then_digits(s, letters, digits) do
  cond do
    # Reject anything outside digits and upper-case letters first.
    not is_upper_alnum(s) ->
      {:error, :characters}

    # The total length is fixed by the layout.
    byte_size(s) != letters + digits ->
      {:error, :length}

    # The prefix must be all letters and the rest all digits.
    is_upper(binary_part(s, 0, letters)) and is_digits(binary_part(s, letters, digits)) ->
      :ok

    true ->
      {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("C12345", :length)
  expect("0123456", :structure)
end

# ==== romania-pasaport
defp validate_compact(s) do
  # Format only: two letters then six digits. No check digit is applied because none is
  # published.
  letters_then_digits(s, 2, 6)
end

# Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
# a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
# `Length`, and letters and digits in the wrong places are `Structure`.
defp letters_then_digits(s, letters, digits) do
  cond do
    # Reject anything outside digits and upper-case letters first.
    not is_upper_alnum(s) ->
      {:error, :characters}

    # The total length is fixed by the layout.
    byte_size(s) != letters + digits ->
      {:error, :length}

    # The prefix must be all letters and the rest all digits.
    is_upper(binary_part(s, 0, letters)) and is_digits(binary_part(s, letters, digits)) ->
      :ok

    true ->
      {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("AB12345", :length)
  expect("0B123456", :structure)
end

# ==== slovensko-pas
defp validate_compact(s) do
  # Format only: two letters then seven digits. No check digit is applied because none is
  # published.
  letters_then_digits(s, 2, 7)
end

# Checks that `s` is exactly `letters` upper-case letters followed by `digits` digits:
# a non-alphanumeric or lower-case character is `Characters`, the wrong total length is
# `Length`, and letters and digits in the wrong places are `Structure`.
defp letters_then_digits(s, letters, digits) do
  cond do
    # Reject anything outside digits and upper-case letters first.
    not is_upper_alnum(s) ->
      {:error, :characters}

    # The total length is fixed by the layout.
    byte_size(s) != letters + digits ->
      {:error, :length}

    # The prefix must be all letters and the rest all digits.
    is_upper(binary_part(s, 0, letters)) and is_digits(binary_part(s, letters, digits)) ->
      :ok

    true ->
      {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("AB123456", :length)
  expect("0B1234567", :structure)
end

# ==== lietuva-pasas
defp validate_compact(s) do
  # Format only: eight digits. No check digit is applied because none is published.
  check_digits(s, [8])
end
# TESTS
test "covers worked cases" do
  expect("1234567", :length)
end

# ==== malta-national-identification-number
defp validate_compact(s) do
  cond do
    # Only digits and upper-case letters may appear; anything else is a Characters error.
    not is_upper_alnum(s) ->
      {:error, :characters}

    # Seven digits plus one suffix letter make eight characters.
    byte_size(s) != 8 ->
      {:error, :length}

    # Positions 0-6 must be digits and position 7 one of the eight registration suffix
    # letters; any other letter there is a Structure error. No check digit is applied because
    # none is published.
    is_digits(binary_part(s, 0, 7)) and :binary.at(s, 7) in ~c"ABGHLMPZ" ->
      :ok

    true ->
      {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("0123456", :length)
  expect("A123456M", :structure)
end

# ==== malta-passport-number
defp validate_compact(s) do
  # Format only: seven digits. No check digit is applied because none is published.
  check_digits(s, [7])
end
# TESTS
test "covers worked cases" do
  expect("123456", :length)
end

# ==== nederland-paspoort-nummer
defp validate_compact(s) do
  # Dutch passports and identity cards share one document-number layout.
  dutch_document_number(s)
end

# Checks the Dutch travel-document number layout: nine digits or upper-case letters
# (else `Characters` or `Length`), two letters first, a digit last, and no letter O anywhere
# (else `Structure`). No check digit is published, so none is applied.
defp dutch_document_number(s) do
  cond do
    # Only digits and upper-case letters may appear.
    not is_upper_alnum(s) ->
      {:error, :characters}

    # The document number is always nine characters.
    byte_size(s) != 9 ->
      {:error, :length}

    true ->
      # Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
      # letter O is never issued so it cannot be confused with the digit 0.
      shape =
        is_upper(binary_part(s, 0, 2)) and :binary.at(s, 8) in ?0..?9 and
          ?O not in :binary.bin_to_list(s)

      # Any deviation from that layout is a Structure error.
      if shape, do: :ok, else: {:error, :structure}
  end
end
# TESTS
test "rejects the letter o" do
  # The letter O is never used in a document number.
  expect("SPOCI2014", :structure)
  # The second character must be a letter, not a digit.
  expect("S1ECI2014", :structure)
  # The last character must be a digit.
  expect("SPECI201X", :structure)
end

test "covers worked cases" do
  expect("SPECI201", :length)
end

# ==== nederland-identiteitskaart-nummer
defp validate_compact(s) do
  # Identity cards use the same document-number layout as Dutch passports.
  dutch_document_number(s)
end

# Checks the Dutch travel-document number layout: nine digits or upper-case letters
# (else `Characters` or `Length`), two letters first, a digit last, and no letter O anywhere
# (else `Structure`). No check digit is published, so none is applied.
defp dutch_document_number(s) do
  cond do
    # Only digits and upper-case letters may appear.
    not is_upper_alnum(s) ->
      {:error, :characters}

    # The document number is always nine characters.
    byte_size(s) != 9 ->
      {:error, :length}

    true ->
      # Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
      # letter O is never issued so it cannot be confused with the digit 0.
      shape =
        is_upper(binary_part(s, 0, 2)) and :binary.at(s, 8) in ?0..?9 and
          ?O not in :binary.bin_to_list(s)

      # Any deviation from that layout is a Structure error.
      if shape, do: :ok, else: {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("IZR12345", :length)
  expect("0ZR123456", :structure)
end

# ==== pilipinas-philhealth-identification-number
defp validate_compact(s) do
  # Format only: twelve digits. No check digit is applied because PhilHealth publishes none.
  check_digits(s, [12])
end
# TESTS
test "covers worked cases" do
  expect("12345678901", :length)
end

# ==== hanguk-jumin-deungnok-beonho
defp validate_compact(s) do
  # Digits only (else Characters), thirteen of them (else Length).
  with :ok <- check_digits(s, [13]) do
    # Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    # 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    century =
      case :binary.at(s, 6) do
        c when c in [?9, ?0] -> 1800
        c when c in [?1, ?2, ?5, ?6] -> 1900
        _ -> 2000
      end

    # Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    # must exist, else a Date error. The legacy check digit is not applied because numbers
    # issued since October 2020 no longer satisfy it.
    if is_calendar_date(
         century + field(binary_part(s, 0, 2)),
         field(binary_part(s, 2, 2)),
         field(binary_part(s, 4, 2))
       ) do
      :ok
    else
      {:error, :date}
    end
  end
end
# TESTS
test "uses the century digit" do
  # Century digit 3 means 2000, a leap year, so 29 February exists.
  expect("000229-3000000", :ok)
  # Century digit 1 means 1900, not a leap year, so 29 February does not exist.
  expect("000229-1000000", :date)
end

test "covers worked cases" do
  expect("800101123456", :length)
end

# ==== misr-al-raqm-al-qawmi
defp validate_compact(s) do
  # Governorate codes used in the national ID: 01-04 are the urban governorates (Cairo,
  # Alexandria, Port Said, Suez), 11-19 Lower Egypt, 21-29 Upper Egypt, 31-35 the frontier
  # governorates, and 88 for people born abroad.
  governorates = [
    1, 2, 3, 4, 11, 12, 13, 14, 15, 16, 17, 18, 19, 21, 22, 23, 24, 25, 26, 27, 28, 29, 31, 32,
    33, 34, 35, 88
  ]

  # Digits only (else Characters), fourteen of them (else Length).
  with :ok <- check_digits(s, [14]) do
    # Position 0 is the century of birth: 2 for 1900-1999, 3 for 2000-2099. Other values are
    # not issued, so they are a Structure error.
    century =
      case :binary.at(s, 0) do
        ?2 -> 1900
        ?3 -> 2000
        _ -> nil
      end

    cond do
      century == nil ->
        {:error, :structure}

      # Positions 1-6 are YYMMDD; combined with the century they must be a real date.
      not is_calendar_date(
        century + field(binary_part(s, 1, 2)),
        field(binary_part(s, 3, 2)),
        field(binary_part(s, 5, 2))
      ) ->
        {:error, :date}

      # Positions 7-8 are the governorate of birth, which must be in the table. The serial
      # (9-12) is free and the final digit is not checked because its algorithm is unpublished.
      field(binary_part(s, 7, 2)) in governorates ->
        :ok

      true ->
        {:error, :structure}
    end
  end
end
# TESTS
test "checks century date and governorate" do
  # Century digit 1 is not issued.
  expect("19001011234567", :structure)
  # 30 February 1990 is not a real date.
  expect("29002301234567", :date)
  # Governorate 99 does not exist.
  expect("29001019934567", :structure)
end

test "covers worked cases" do
  expect("2900101123456", :length)
end

# ==== viet-nam-can-cuoc-cong-dan
defp validate_compact(s) do
  # Format only: twelve digits. No check digit is applied because none is published.
  check_digits(s, [12])
end
# TESTS
test "covers worked cases" do
  expect("00108012345", :length)
end

# ==== pakistan-computerized-national-identity-card
defp validate_compact(s) do
  # Digits only (else Characters), thirteen of them (else Length).
  with :ok <- check_digits(s, [13]) do
    # Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
    # they are a Structure error. There is no check digit to apply.
    if :binary.at(s, 0) in ?1..?7, do: :ok, else: {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("352021234567", :length)
  expect("0520212345671", :structure)
end

# ==== colombia-cedula-de-ciudadania
defp validate_compact(s) do
  # Format only: 6 to 10 digits once the dots are removed. There is no check digit.
  check_digits(s, [6, 7, 8, 9, 10])
end
# TESTS
test "covers worked cases" do
  expect("10203040500", :length)
end

# ==== nigeria-national-identification-number
defp validate_compact(s) do
  # Format only: eleven digits. No check digit is applied because none is published.
  check_digits(s, [11])
end
# TESTS
test "covers worked cases" do
  expect("1234567890", :length)
end

# ==== peru-documento-nacional-de-identidad
defp validate_compact(s) do
  cond do
    # Only digits and upper-case letters may appear (the check character can be a letter).
    not is_upper_alnum(s) ->
      {:error, :characters}

    # Eight digits alone, or eight digits plus the check character.
    byte_size(s) != 8 and byte_size(s) != 9 ->
      {:error, :length}

    # The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    # Characters because the number part allows only digits.
    not is_digits(binary_part(s, 0, 8)) ->
      {:error, :characters}

    # Without the optional check character there is nothing more to verify.
    byte_size(s) == 8 ->
      :ok

    true ->
      # r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
      # the two equivalent check tables below.
      r = rem(weighted_sum(digits_of(binary_part(s, 0, 8)), [3, 2, 7, 6, 5, 4, 3, 2]), 11)
      check = :binary.at(s, 8)
      # The check may be printed as a digit (table 65432110987) or as a letter (table
      # KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
      if :binary.at("65432110987", r) == check or :binary.at("KJIHGFEDCBA", r) == check,
        do: :ok,
        else: {:error, :checksum}
  end
end
# TESTS
test "accepts with or without the check character" do
  # The bare eight-digit number has no check to fail.
  expect("10117410", :ok)
  # The letter form of the check character is accepted (G pairs with digit 2).
  expect("10117410-G", :ok)
  # A wrong check digit is rejected.
  expect("10117410-3", :checksum)
end

test "covers worked cases" do
  expect("1011741020", :length)
end

# ==== republica-dominicana-cedula-de-identidad-y-electoral
defp validate_compact(s) do
  # Format only: eleven digits. The Luhn check is not enforced here because some valid early
  # cédulas fail it; luhn_check_passes exposes it as an advisory check instead.
  check_digits(s, [11])
end

@doc ~S"""
True when the cédula, separators ignored, passes the Luhn check. A failure is a warning,
not a rejection: a few early numbers fail it and are still valid.

## Examples

    iex> PublicProjects.RepublicaDominicanaCedulaDeIdentidadYElectoral.luhn_check_passes("001-1391820-5")
    true
"""
@spec luhn_check_passes(String.t()) :: boolean()
def luhn_check_passes(value) when is_binary(value) do
  # Strip the dashes, then run the standard Luhn check over all eleven digits.
  luhn_valid(compact_unchecked(value))
end
# TESTS
test "luhn is advisory" do
  # A number failing Luhn is still accepted by validate.
  expect("001-1391820-4", :ok)
  # The advisory check reports the Luhn failure.
  refute luhn_check_passes("001-1391820-4")
  # The documented example passes, while empty or non-digit strings fail.
  assert luhn_check_passes("001-1391820-5")
  refute luhn_check_passes("")
  refute luhn_check_passes("001-1391820-A")
end

test "covers worked cases" do
  expect("0011391820", :length)
end

# ==== costa-rica-cedula-de-identidad
defp validate_compact(s) do
  # Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
  # (else Length).
  with :ok <- check_digits(s, [9, 10]) do
    # Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    # with 0 has no place for its extra digit, so it is a Structure error.
    s =
      cond do
        byte_size(s) != 10 -> s
        :binary.at(s, 0) == ?0 -> binary_part(s, 1, 9)
        true -> nil
      end

    cond do
      s == nil -> {:error, :structure}
      # The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
      # is no check digit to apply.
      String.starts_with?(s, "0") -> {:error, :structure}
      true -> :ok
    end
  end
end

defp compact_unchecked(value) do
  # Trim white space as Rust's str trim does (the Unicode White_Space set): leading white
  # space is dropped, then the run of digits and dashes that follows is the dashed-layout
  # candidate, which counts only when nothing but white space comes after it.
  {core, tail} = cr_split_core(cr_trim_leading(value), "")
  # Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
  parts = if cr_all_white_space(tail), do: String.split(core, "-"), else: []

  # Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
  # at most four digits each (the leading zeros are often omitted when written).
  case parts do
    [p, t, a] ->
      if is_digits(p) and is_digits(t) and is_digits(a) and byte_size(p) == 1 and
           byte_size(t) <= 4 and byte_size(a) <= 4 do
        # Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        p <> String.pad_leading(t, 4, "0") <> String.pad_leading(a, 4, "0")
      else
        strip_separators(value)
      end

    # Any other written form: just remove separators and let validate_compact judge it.
    _ ->
      strip_separators(value)
  end
end

# The Unicode White_Space code points, the set Rust's char is_whitespace (and so str trim) uses.
defp cr_white_space?(c) do
  c in 0x09..0x0D or c in [0x20, 0x85, 0xA0, 0x1680] or c in 0x2000..0x200A or
    c in [0x2028, 0x2029, 0x202F, 0x205F, 0x3000]
end

# The value without its leading white space (an invalid UTF-8 byte stops the scan).
defp cr_trim_leading(<<c::utf8, rest::binary>> = value) do
  if cr_white_space?(c), do: cr_trim_leading(rest), else: value
end

defp cr_trim_leading(value), do: value

# Splits off the leading run of digits and dashes: {run, what follows}.
defp cr_split_core(<<b, rest::binary>>, acc) when b in ?0..?9 or b == ?- do
  cr_split_core(rest, acc <> <<b>>)
end

defp cr_split_core(rest, acc), do: {acc, rest}

# True when the binary is nothing but white space (so trimming removes all of it).
defp cr_all_white_space(<<c::utf8, rest::binary>>) do
  cr_white_space?(c) and cr_all_white_space(rest)
end

defp cr_all_white_space(<<>>), do: true
defp cr_all_white_space(_), do: false
# TESTS
test "reads the dashed form" do
  # The dashed form with short parts is zero-padded to nine digits.
  assert compact("1-613-584") == "106130584"
  # That padded form is then accepted.
  expect("1-613-584", :ok)
  # Unicode White_Space is trimmed; U+001C and overlong UTF-8 are not.
  assert compact("\u{a0}1-613-584\u{3000}") == "106130584"
  expect("\u{a0}1-613-584\u{3000}", :ok)
  expect("\u{1c}1-613-584", :characters)
  expect(<<0xC0, 0xA0>> <> "1-613-584", :characters)
  # The ten-digit form with a leading zero is accepted.
  expect("0106130584", :ok)
  # After the leading zero is dropped, province 0 remains, which does not exist.
  expect("0006130584", :structure)
end

test "covers worked cases" do
  expect("10613058", :length)
end

# ==== guatemala-codigo-unico-de-identificacion
defp validate_compact(s) do
  # Number of municipalities in each of the 22 departments, indexed by department code
  # minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
  municipalities = [17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17]
  # Digits only (else Characters), thirteen of them (else Length).
  with :ok <- check_digits(s, [13]) do
    # Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    # (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    department = field(binary_part(s, 9, 2))
    municipality = field(binary_part(s, 11, 2))
    # Look up the municipality count for the department; department 00 underflows and codes
    # above 22 fall off the table, both reported as Structure.
    count = if department in 1..22, do: Enum.at(municipalities, department - 1), else: nil

    cond do
      count == nil -> {:error, :structure}
      # The municipality must be 01 up to that department's count, else Structure.
      municipality in 1..count -> :ok
      true -> {:error, :structure}
    end
  end
end
# TESTS
test "checks department and municipality" do
  # Department 23 does not exist.
  expect("2643138602301", :structure)
  # Department 01 has only 17 municipalities, so 18 is out of range.
  expect("2643138600118", :structure)
  # Municipality 17, the last one in department 01, is accepted.
  expect("2643138600117", :ok)
end

test "covers worked cases" do
  expect("264313860010", :length)
end

# ==== mauritius-national-identity-card-number
defp validate_compact(s) do
  # The checksum alphabet: a character's value is its index here (0-9 then A=10 to Z=35).
  # Only the first 17 entries (0-9, A-G) can appear as a check character.
  alphabet = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"

  cond do
    # Only digits and upper-case letters may appear.
    not is_upper_alnum(s) ->
      {:error, :characters}

    # Letter + DDMMYY + six-digit serial + check character = 14.
    byte_size(s) != 14 ->
      {:error, :length}

    # Position 0 is the surname initial (a letter); positions 1-12 (date and serial) are
    # digits. Anything else is a Structure error.
    :binary.at(s, 0) not in ?A..?Z or not is_digits(binary_part(s, 1, 12)) ->
      {:error, :structure}

    # Positions 1-2 are the day and 3-4 the month. The century of YY is unknown, so only the
    # month-day pair is checked (29 February always allowed); else a Date error.
    not is_month_day(field(binary_part(s, 3, 2)), field(binary_part(s, 1, 2))) ->
      {:error, :date}

    true ->
      # Value of a character: its index in ALPHABET (always found, since s is upper alnum).
      value = fn c ->
        case :binary.match(alphabet, <<c>>) do
          {i, _} -> i
          :nomatch -> 0
        end
      end

      # Weighted sum of positions 0-12 with weights 14 down to 2.
      sum =
        binary_part(s, 0, 13)
        |> :binary.bin_to_list()
        |> Enum.zip([14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2])
        |> Enum.map(fn {c, w} -> value.(c) * w end)
        |> Enum.sum()

      # The check index is (17 - sum mod 17) mod 17, so a sum divisible by 17 gives 0, not 17.
      index = rem(17 - rem(sum, 17), 17)
      # The last character (position 13) must be ALPHABET[index], else a Checksum error.
      if :binary.at(alphabet, index) == :binary.at(s, 13), do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "checks date and check character" do
  # A wrong check character is rejected.
  expect("J0101801234566", :checksum)
  # Day 32 is not a real day of the month.
  expect("J3201801234565", :date)
end

test "covers worked cases" do
  expect("J010180123456", :length)
  expect("00101801234565", :structure)
end

# ==== ghana-card-personal-identification-number
defp validate_compact(s) do
  cond do
    # Only digits and upper-case letters may appear once the hyphens are removed.
    not is_upper_alnum(s) ->
      {:error, :characters}

    # Three letters + 8 to 10 digits + one check character gives 12 to 14 characters.
    byte_size(s) not in 12..14 ->
      {:error, :length}

    # Positions 0-2 are the country prefix (letters) and everything up to the last character
    # is digits. The final character is left unchecked because its algorithm is unpublished.
    is_upper(binary_part(s, 0, 3)) and is_digits(binary_part(s, 3, byte_size(s) - 4)) ->
      :ok

    true ->
      {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("00000000000000000000", :length)
  expect("0HA1234567891", :structure)
end

# ==== ityopya-fayda-identification-number
defp validate_compact(s) do
  # Format only: twelve digits. No check digit is applied because none is published.
  check_digits(s, [12])
end
# TESTS
test "covers worked cases" do
  expect("12345678901", :length)
end

# ==== bangladesh-national-identity-card
defp validate_compact(s) do
  # Format only: 10, 13 or 17 digits, one per card generation. No check digit is applied
  # because none is published.
  check_digits(s, [10, 13, 17])
end
# TESTS
test "covers worked cases" do
  expect("123456789", :length)
end

# ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
defp validate_compact(s) do
  # Digits only (else Characters), fourteen of them (else Length).
  with :ok <- check_digits(s, [14]) do
    # Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    # other values are a Structure error. No check digit is applied because none is published.
    if :binary.at(s, 0) in ?1..?6, do: :ok, else: {:error, :structure}
  end
end
# TESTS
test "covers worked cases" do
  expect("3123456789012", :length)
  expect("01234567890123", :structure)
end

# ==== sri-lanka-national-identity-card
defp validate_compact(s) do
  # Only digits and upper-case letters may appear (the old form ends in V or X).
  if not is_upper_alnum(s) do
    {:error, :characters}
  else
    # Pick out the three-digit day-of-year field according to the form:
    # old form (10): YY at 0-1, day at 2-4, then serial, check digit and V/X at position 9;
    # new form (12): YYYY at 0-3, day at 4-6. A right length with the wrong shape is Structure;
    # any other length is Length.
    day =
      cond do
        byte_size(s) == 10 and is_digits(binary_part(s, 0, 9)) and :binary.at(s, 9) in [?V, ?X] ->
          field(binary_part(s, 2, 3))

        byte_size(s) == 12 and is_digits(s) ->
          field(binary_part(s, 4, 3))

        byte_size(s) in [10, 12] ->
          :structure

        true ->
          :length
      end

    cond do
      is_atom(day) -> {:error, day}
      # The day is 1-366 for a man or 501-866 for a woman (500 added); anything else is a Date
      # error. No check digit is applied because none is published.
      day in 1..366 or day in 501..866 -> :ok
      true -> {:error, :date}
    end
  end
end
# TESTS
test "accepts both forms" do
  # The twelve-digit form issued since 2016.
  expect("197419202757", :ok)
  # Day 399 falls between the male and female ranges.
  expect("743992757V", :date)
  # The old form must end in V or X.
  expect("742192757Q", :structure)
end

test "covers worked cases" do
  expect("742192757", :length)
end
