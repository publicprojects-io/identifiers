defmodule PublicProjects.CeskoRodneCislo do
  @moduledoc ~S"""
  Validates the Birth Number / National Identification Number of Czech Republic (Rodné číslo
  (RČ)).

  Nine- or ten-digit number in the form YYXXDD/SSSC: YY is the last two digits of the year of
  birth; XX is the month of birth (01–12 for men, 51–62 for women, with +70 used when serial
  numbers run out); DD is the day; SSS is a serial number; and C is a check digit (omitted for
  people born before 1 January 1954). A ten-digit number must be divisible by 11.

  YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number
  divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985).
  The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.

  The rules are tried in order and the first one broken is reported:

  * `:characters`: a character outside the identifier's alphabet, such as a letter where only
    digits belong, a lower-case letter, or a symbol.
  * `:length`: too few or too many characters once separators are removed.
  * `:structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block,
    a region code that does not exist, or a serial that is never issued.
  * `:date`: the embedded date of birth is not a real calendar date.
  * `:checksum`: the check digit or check letter does not match the rest of the number, which
    usually means a typing mistake.

  Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  that passes is well formed; it does not prove that the identifier was issued.

  ## Examples

      iex> PublicProjects.CeskoRodneCislo.validate("736028/5163")
      :ok
      iex> PublicProjects.CeskoRodneCislo.validate("§36028/5163")
      {:error, :characters}
      iex> PublicProjects.CeskoRodneCislo.compact("736028/5163")
      "7360285163"

  This module is the Elixir twin of the Rust crate `cesko-rodne-cislo`: same rules, same error
  kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A Birth Number / National Identification Number (Czech Republic) that has passed `validate/1`,
  held in its compact form. Make one with `parse/1` or `parse!/1`; two spellings of one identifier
  give equal structs.
  """
  @type t :: %__MODULE__{value: String.t()}

  @typedoc """
  Why an identifier failed validation: which rule it broke. The kinds are the same in every
  identifier package of this family, and match the Rust crates' `Error` variants:

  * `:characters`: Characters that cannot appear in this identifier. For this identifier: a
    character outside the identifier's alphabet, such as a letter where only digits belong, a
    lower-case letter, or a symbol.
  * `:length`: The wrong number of characters. For this identifier: too few or too many characters
    once separators are removed.
  * `:checksum`: The check digit or check letter does not match. For this identifier: the check
    digit or check letter does not match the rest of the number, which usually means a typing
    mistake.
  * `:date`: An embedded date of birth that is not a real calendar date. For this identifier: the
    embedded date of birth is not a real calendar date.
  * `:structure`: Another structural rule of the scheme (an unassigned prefix, a reserved block,
    an impossible serial). For this identifier: a rule of the scheme is broken, such as an
    unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
    never issued.
  """
  @type kind :: :characters | :length | :checksum | :date | :structure

  defmodule Error do
    @moduledoc """
    Raised by `PublicProjects.CeskoRodneCislo.parse!/1` when a value fails validation. The `:kind`
    field is the rule broken; the message is `PublicProjects.CeskoRodneCislo.describe(kind)` and
    never contains any part of the input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.CeskoRodneCislo.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}), do: PublicProjects.CeskoRodneCislo.describe(kind)
  end

  @doc ~S"""
  Validates a Birth Number / National Identification Number (Czech Republic). The value is first
  reduced to its compact form; the rules then run in order and the first one broken is returned as
  `{:error, kind}`. Returns `:ok` when every rule passes. A passing value is well formed; it is
  not proof that the identifier was issued.

  ## Examples

      iex> PublicProjects.CeskoRodneCislo.validate("736028/5163")
      :ok
      iex> PublicProjects.CeskoRodneCislo.validate("§36028/5163")
      {:error, :characters}
  """
  @spec validate(String.t()) :: :ok | {:error, kind()}
  def validate(value) when is_binary(value) do
    # Separators are removed first, then the identifier's own rules run on what remains.
    validate_compact(compact_unchecked(value))
  end

  @doc ~S"""
  Returns `true` when `validate/1` accepts the identifier.

  ## Examples

      iex> PublicProjects.CeskoRodneCislo.valid?("736028/5163")
      true
      iex> PublicProjects.CeskoRodneCislo.valid?("")
      false
  """
  @spec valid?(String.t()) :: boolean()
  def valid?(value) when is_binary(value), do: validate(value) == :ok

  @doc ~S"""
  Returns the form that is validated and stored. The identifier with its separators (space, dot,
  dash, slash) removed; nothing else is touched. It never fails: validation, not normalization,
  decides whether a value is acceptable. Applying it twice gives the same result as applying it
  once.

  ## Examples

      iex> PublicProjects.CeskoRodneCislo.compact("736028/5163")
      "7360285163"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.CeskoRodneCislo.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.CeskoRodneCislo` struct.

  ## Examples

      iex> PublicProjects.CeskoRodneCislo.parse("736028/5163")
      {:ok, %PublicProjects.CeskoRodneCislo{value: "7360285163"}}
      iex> PublicProjects.CeskoRodneCislo.parse("§36028/5163")
      {:error, :characters}
  """
  @spec parse(String.t()) :: {:ok, t()} | {:error, kind()}
  def parse(value) when is_binary(value) do
    case validate(value) do
      :ok -> {:ok, %__MODULE__{value: compact_unchecked(value)}}
      {:error, kind} -> {:error, kind}
    end
  end

  @doc ~S"""
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.CeskoRodneCislo.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.CeskoRodneCislo.parse!("736028/5163"))
      "7360285163"
      iex> PublicProjects.CeskoRodneCislo.parse!("§36028/5163")
      ** (PublicProjects.CeskoRodneCislo.Error) characters that cannot appear in this identifier
  """
  @spec parse!(String.t()) :: t()
  def parse!(value) when is_binary(value) do
    case parse(value) do
      {:ok, id} -> id
      {:error, kind} -> raise Error, kind: kind
    end
  end

  defimpl String.Chars do
    def to_string(%{value: value}), do: value
  end

  # -------------------------------------------------------------------------------------------
  # The validator. It receives the compact form and applies the scheme's rules in order,
  # returning the first rule broken as {:error, kind}, or :ok when every rule passes. It
  # returns exactly what the Rust crate's validator returns for the same input.

  defp validate_compact(s) do
    # Only digits (else Characters); nine (old format) or ten (with check digit), else Length.
    with :ok <- check_digits(s, [9, 10]) do
      # Positions 1-2 are the year, 3-4 the month (with offsets), 5-6 the day.
      yy = field(binary_part(s, 0, 2))
      month = field(binary_part(s, 2, 2))
      day = field(binary_part(s, 4, 2))

      # The nine-digit form was only issued before 1954; a nine-digit number with a year of
      # 54 or above is not a shape that exists (Structure).
      if byte_size(s) == 9 and yy >= 54 do
        {:error, :structure}
      else
        # Women have 50 added to the month; remove it.
        month = if month > 50, do: month - 50, else: month
        # Since 2004, 20 more is added when all serial numbers for a birth date are used up;
        # remove that too (a woman's month can thus be 71-82).
        month = if month > 20, do: month - 20, else: month
        # Ten-digit numbers started in 1954, so a ten-digit number with a year below 54 is from
        # the 2000s; everything else is from the 1900s.
        year = if byte_size(s) == 10 and yy < 54, do: 2000 + yy, else: 1900 + yy

        cond do
          # The full date must exist in that year (else Date).
          not is_calendar_date(year, month, day) ->
            {:error, :date}

          # The old nine-digit numbers have no check digit, so a valid date is all there is.
          byte_size(s) == 9 ->
            :ok

          true ->
            # Positions 1-9 and the check digit in position 10.
            first9 = number(binary_part(s, 0, 9))
            check = number(binary_part(s, 9, 1))

            # The check digit makes the whole ten-digit number divisible by 11. When the first nine
            # modulo 11 gave 10, no digit could do that, and until 1985 such numbers were issued
            # with a check of 0 instead. Neither case holding is a Checksum error.
            if rem(number(s), 11) == 0 or (rem(first9, 11) == 10 and check == 0) do
              :ok
            else
              {:error, :checksum}
            end
        end
      end
    end
  end

  # Removes separators; see compact/1.
  defp compact_unchecked(value) do
    strip_separators(value)
  end

  # -------------------------------------------------------------------------------------------
  # Private helpers. Each identifier package carries its own copy of the helpers it uses, so
  # the packages share no code and have no dependencies.

  # The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
  # The separators are ASCII, so working on bytes leaves every multi-byte character intact.
  defp strip_separators(value) do
    for <<b <- value>>, b not in [?\s, ?., ?-, ?/], into: "", do: <<b>>
  end

  # True when `s` is non-empty and every byte is an ASCII digit.
  defp is_digits(s) do
    s != "" and Enum.all?(:binary.bin_to_list(s), &(&1 in ?0..?9))
  end

  # Every byte a digit (else :characters), and one of the allowed lengths (else :length).
  defp check_digits(s, lengths) do
    cond do
      not is_digits(s) -> {:error, :characters}
      byte_size(s) not in lengths -> {:error, :length}
      true -> :ok
    end
  end

  # The decimal value of an all-digit string; long input saturates at 2^64 - 1, as Rust's u64.
  defp number(s) do
    for <<b <- s>>, reduce: 0 do
      n -> min(n * 10 + rem(b + 208, 256), 18_446_744_073_709_551_615)
    end
  end

  # The decimal value of a short all-digit field (a day, a month, a year); saturates at 2^32 - 1.
  defp field(s) do
    min(number(s), 4_294_967_295)
  end

  # True when year, month (1 to 12) and day name a real calendar day; the year is a full year.
  defp is_calendar_date(year, month, day) do
    leap = (rem(year, 4) == 0 and rem(year, 100) != 0) or rem(year, 400) == 0

    last =
      case month do
        m when m in [1, 3, 5, 7, 8, 10, 12] -> 31
        m when m in [4, 6, 9, 11] -> 30
        2 -> if leap, do: 29, else: 28
        _ -> 0
      end

    day >= 1 and day <= last
  end
end
