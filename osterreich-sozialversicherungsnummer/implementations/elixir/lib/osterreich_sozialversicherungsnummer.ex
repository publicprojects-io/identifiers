defmodule PublicProjects.OsterreichSozialversicherungsnummer do
  @moduledoc ~S"""
  Validates the Social Insurance Number (SVNR) of Austria (Sozialversicherungsnummer (SVNR)).

  Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not
  zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode
  date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by
  one and the check digit recalculated.

  Ten digits: a three-digit serial (the first not zero), a check digit, and the date of birth
  DDMMYY. The check is the sum of the other nine digits times 3 7 9 5 8 4 2 1 6 modulo 11; a
  remainder of 10 is never issued.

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

      iex> PublicProjects.OsterreichSozialversicherungsnummer.validate("1237 010180")
      :ok
      iex> PublicProjects.OsterreichSozialversicherungsnummer.validate("§237 010180")
      {:error, :characters}
      iex> PublicProjects.OsterreichSozialversicherungsnummer.compact("1237 010180")
      "1237010180"

  This module is the Elixir twin of the Rust crate `osterreich-sozialversicherungsnummer`: same
  rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A Social Insurance Number (SVNR) (Austria) that has passed `validate/1`, held in its compact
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
    an impossible serial). For this identifier: a rule of the scheme is broken, such as an
    unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
    never issued.
  """
  @type kind :: :characters | :length | :checksum | :date | :structure

  defmodule Error do
    @moduledoc """
    Raised by `PublicProjects.OsterreichSozialversicherungsnummer.parse!/1` when a value fails
    validation. The `:kind` field is the rule broken; the message is
    `PublicProjects.OsterreichSozialversicherungsnummer.describe(kind)` and never contains any
    part of the input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.OsterreichSozialversicherungsnummer.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}),
      do: PublicProjects.OsterreichSozialversicherungsnummer.describe(kind)
  end

  @doc ~S"""
  Validates a Social Insurance Number (SVNR) (Austria). The value is first reduced to its compact
  form; the rules then run in order and the first one broken is returned as `{:error, kind}`.
  Returns `:ok` when every rule passes. A passing value is well formed; it is not proof that the
  identifier was issued.

  ## Examples

      iex> PublicProjects.OsterreichSozialversicherungsnummer.validate("1237 010180")
      :ok
      iex> PublicProjects.OsterreichSozialversicherungsnummer.validate("§237 010180")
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

      iex> PublicProjects.OsterreichSozialversicherungsnummer.valid?("1237 010180")
      true
      iex> PublicProjects.OsterreichSozialversicherungsnummer.valid?("")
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

      iex> PublicProjects.OsterreichSozialversicherungsnummer.compact("1237 010180")
      "1237010180"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.OsterreichSozialversicherungsnummer.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.OsterreichSozialversicherungsnummer` struct.

  ## Examples

      iex> PublicProjects.OsterreichSozialversicherungsnummer.parse("1237 010180")
      {:ok, %PublicProjects.OsterreichSozialversicherungsnummer{value: "1237010180"}}
      iex> PublicProjects.OsterreichSozialversicherungsnummer.parse("§237 010180")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.OsterreichSozialversicherungsnummer.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.OsterreichSozialversicherungsnummer.parse!("1237 010180"))
      "1237010180"
      iex> PublicProjects.OsterreichSozialversicherungsnummer.parse!("§237 010180")
      ** (PublicProjects.OsterreichSozialversicherungsnummer.Error) characters that cannot appear in this identifier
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
    # Only digits (else Characters), exactly ten (else Length).
    with :ok <- check_digits(s, [10]) do
      # Digit values: d[0..3] serial, d[3] check digit, d[4..10] DDMMYY.
      d = digits_of(s)

      cond do
        # Serial numbers never start with 0 (Structure).
        hd(d) == 0 ->
          {:error, :structure}

        # Positions 7-8 are the month and 5-6 the day; the year in 9-10 has no century, so the
        # pair only needs to exist in some year, 29 February included (else Date).
        not is_month_day(field(binary_part(s, 6, 2)), field(binary_part(s, 4, 2))) ->
          {:error, :date}

        true ->
          # Weights 3 7 9 for the serial, 0 for the check digit itself (position 4), and
          # 5 8 4 2 1 6 for the date; the remainder modulo 11 is the check digit.
          remainder = rem(weighted_sum(d, [3, 7, 9, 0, 5, 8, 4, 2, 1, 6]), 11)
          # A remainder of 10 cannot be one digit, so such serials are skipped when issuing;
          # otherwise the fourth digit must match. Both failures are Checksum.
          if remainder != 10 and remainder == Enum.at(d, 3), do: :ok, else: {:error, :checksum}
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

  # True when month and day could be a real day in some year: February allows 29, because the
  # century of a two-digit year is not always known.
  defp is_month_day(month, day) do
    is_calendar_date(2000, month, day)
  end
end
