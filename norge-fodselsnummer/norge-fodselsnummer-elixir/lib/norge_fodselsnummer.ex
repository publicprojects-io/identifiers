defmodule PublicProjects.NorgeFodselsnummer do
  @moduledoc ~S"""
  Validates the Birth Number / 11-digit Personal ID of Norway (Fødselsnummer).

  Eleven digits where the first six are the date of birth (DDMMYY) and the next three are a
  personal/serial number — odd for males, even for females. The final two digits are check digits
  computed using a weighted Modulus-11.

  Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits (weights
  3 7 6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check that would be
  10 is never issued. A D-number adds 4 to the first digit of the day, an H-number adds 4 to the
  first digit of the month. The century comes from the individual number and the year.

  The rules are tried in order and the first one broken is reported:

  * `:characters`: a character outside the identifier's alphabet, such as a letter where only
    digits belong, a lower-case letter, or a symbol.
  * `:length`: too few or too many characters once separators are removed.
  * `:date`: the embedded date of birth is not a real calendar date.
  * `:checksum`: the check digit or check letter does not match the rest of the number, which
    usually means a typing mistake.

  Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  that passes is well formed; it does not prove that the identifier was issued.

  ## Examples

      iex> PublicProjects.NorgeFodselsnummer.validate("01010750160")
      :ok
      iex> PublicProjects.NorgeFodselsnummer.validate("§1010750160")
      {:error, :characters}
      iex> PublicProjects.NorgeFodselsnummer.compact("01010750160")
      "01010750160"

  This module is the Elixir twin of the Rust crate `norge-fodselsnummer`: same rules, same error
  kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A Birth Number / 11-digit Personal ID (Norway) that has passed `validate/1`, held in its compact
  form. Make one with `parse/1` or `parse!/1`; two spellings of one identifier give equal structs.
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
    an impossible serial). Never reported by this identifier; it exists so that every identifier
    package has the same error kinds.
  """
  @type kind :: :characters | :length | :checksum | :date | :structure

  defmodule Error do
    @moduledoc """
    Raised by `PublicProjects.NorgeFodselsnummer.parse!/1` when a value fails validation. The
    `:kind` field is the rule broken; the message is
    `PublicProjects.NorgeFodselsnummer.describe(kind)` and never contains any part of the input,
    so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.NorgeFodselsnummer.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}), do: PublicProjects.NorgeFodselsnummer.describe(kind)
  end

  @doc ~S"""
  Validates a Birth Number / 11-digit Personal ID (Norway). The value is first reduced to its
  compact form; the rules then run in order and the first one broken is returned as `{:error,
  kind}`. Returns `:ok` when every rule passes. A passing value is well formed; it is not proof
  that the identifier was issued.

  ## Examples

      iex> PublicProjects.NorgeFodselsnummer.validate("01010750160")
      :ok
      iex> PublicProjects.NorgeFodselsnummer.validate("§1010750160")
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

      iex> PublicProjects.NorgeFodselsnummer.valid?("01010750160")
      true
      iex> PublicProjects.NorgeFodselsnummer.valid?("")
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

      iex> PublicProjects.NorgeFodselsnummer.compact("01010750160")
      "01010750160"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.NorgeFodselsnummer.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.NorgeFodselsnummer` struct.

  ## Examples

      iex> PublicProjects.NorgeFodselsnummer.parse("01010750160")
      {:ok, %PublicProjects.NorgeFodselsnummer{value: "01010750160"}}
      iex> PublicProjects.NorgeFodselsnummer.parse("§1010750160")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.NorgeFodselsnummer.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.NorgeFodselsnummer.parse!("01010750160"))
      "01010750160"
      iex> PublicProjects.NorgeFodselsnummer.parse!("§1010750160")
      ** (PublicProjects.NorgeFodselsnummer.Error) characters that cannot appear in this identifier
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
    # Only digits (else Characters), exactly eleven (else Length).
    with :ok <- check_digits(s, [11]) do
      # Digit values: d[0..6] date, d[6..9] individual number, d[9] and d[10] check digits.
      d = digits_of(s)
      # Positions 1-2 are the day and 3-4 the month of birth.
      day = field(binary_part(s, 0, 2))
      month = field(binary_part(s, 2, 2))
      # A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
      # to the day; remove it to get the real day.
      day = if day > 40, do: day - 40, else: day
      # An H-number (a temporary health-care number) adds 40 to the month in the same way.
      month = if month > 40, do: month - 40, else: month
      # Positions 5-6 are the year within the century.
      yy = field(binary_part(s, 4, 2))
      # Positions 7-9 are the individual number; its range, together with the year, fixes the
      # century of birth.
      serial = field(binary_part(s, 6, 3))
      # Allocation rules:
      #   000-499 -> 1900-1999
      #   500-749 with year 54-99 -> 1854-1899
      #   900-999 with year 40-99 -> 1940-1999
      #   500-999 with year 00-39 -> 2000-2039
      # Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
      # birth year cannot be determined and the number is reported as Date.
      century =
        cond do
          serial < 500 -> 1900
          serial < 750 and yy >= 54 -> 1800
          serial >= 900 and yy >= 40 -> 1900
          yy < 40 -> 2000
          true -> nil
        end

      cond do
        century == nil ->
          {:error, :date}

        # The resulting full date must exist, leap years included (else Date).
        not is_calendar_date(century + yy, month, day) ->
          {:error, :date}

        true ->
          # Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is
          # written as 0. A result of 10 is kept as 10 so it can be rejected below.
          k = fn weights ->
            case 11 - rem(weighted_sum(d, weights), 11) do
              11 -> 0
              n -> n
            end
          end

          # The first check digit (position 10) covers the nine date and individual digits.
          k1 = k.([3, 7, 6, 1, 8, 9, 4, 5, 2])
          # The second check digit (position 11) covers those nine plus the first check digit.
          k2 = k.([5, 4, 3, 2, 7, 6, 5, 4, 3, 2])

          # Both must match their positions, and neither may be 10, because individual numbers
          # that would produce a two-digit check are skipped when numbers are issued (Checksum).
          if k1 == Enum.at(d, 9) and k2 == Enum.at(d, 10) and k1 != 10 and k2 != 10 do
            :ok
          else
            {:error, :checksum}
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

  # The value of each byte of an all-digit string, as a list.
  defp digits_of(s) do
    for <<b <- s>>, do: rem(b + 208, 256)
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

  # The sum of each digit times its weight, over as many digits as there are weights.
  defp weighted_sum(digits, weights) do
    digits |> Enum.zip(weights) |> Enum.map(fn {d, w} -> d * w end) |> Enum.sum()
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
