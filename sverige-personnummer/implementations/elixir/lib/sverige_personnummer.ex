defmodule PublicProjects.SverigePersonnummer do
  @moduledoc ~S"""
  Validates the Personal Identity Number of Sweden (Personnummer).

  National identification number issued by Skatteverket since 1947, twelve digits CCYYMMDDZZZQ in
  automated data (or ten digits when the century is implicit). CCYYMMDD is the date of birth, ZZZ
  is the individual serial number whose third digit is odd for males and even for females, and Q
  is a Luhn check digit.

  Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit
  form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+"
  that marks someone aged 100 or more is a separator here.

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

      iex> PublicProjects.SverigePersonnummer.validate("811218-9876")
      :ok
      iex> PublicProjects.SverigePersonnummer.validate("§11218-9876")
      {:error, :characters}
      iex> PublicProjects.SverigePersonnummer.compact("811218-9876")
      "8112189876"

  This module is the Elixir twin of the Rust crate `sverige-personnummer`: same rules, same error
  kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A Personal Identity Number (Sweden) that has passed `validate/1`, held in its compact form. Make
  one with `parse/1` or `parse!/1`; two spellings of one identifier give equal structs.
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
    Raised by `PublicProjects.SverigePersonnummer.parse!/1` when a value fails validation. The
    `:kind` field is the rule broken; the message is
    `PublicProjects.SverigePersonnummer.describe(kind)` and never contains any part of the input,
    so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.SverigePersonnummer.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}), do: PublicProjects.SverigePersonnummer.describe(kind)
  end

  @doc ~S"""
  Validates a Personal Identity Number (Sweden). The value is first reduced to its compact form;
  the rules then run in order and the first one broken is returned as `{:error, kind}`. Returns
  `:ok` when every rule passes. A passing value is well formed; it is not proof that the
  identifier was issued.

  ## Examples

      iex> PublicProjects.SverigePersonnummer.validate("811218-9876")
      :ok
      iex> PublicProjects.SverigePersonnummer.validate("§11218-9876")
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

      iex> PublicProjects.SverigePersonnummer.valid?("811218-9876")
      true
      iex> PublicProjects.SverigePersonnummer.valid?("")
      false
  """
  @spec valid?(String.t()) :: boolean()
  def valid?(value) when is_binary(value), do: validate(value) == :ok

  @doc ~S"""
  Returns the form that is validated and stored. The identifier as the validator reads it:
  separators removed (also removes "+"); nothing else is touched. It never fails: validation, not
  normalization, decides whether a value is acceptable. Applying it twice gives the same result as
  applying it once.

  ## Examples

      iex> PublicProjects.SverigePersonnummer.compact("811218-9876")
      "8112189876"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.SverigePersonnummer.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.SverigePersonnummer` struct.

  ## Examples

      iex> PublicProjects.SverigePersonnummer.parse("811218-9876")
      {:ok, %PublicProjects.SverigePersonnummer{value: "8112189876"}}
      iex> PublicProjects.SverigePersonnummer.parse("§11218-9876")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.SverigePersonnummer.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.SverigePersonnummer.parse!("811218-9876"))
      "8112189876"
      iex> PublicProjects.SverigePersonnummer.parse!("§11218-9876")
      ** (PublicProjects.SverigePersonnummer.Error) characters that cannot appear in this identifier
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
    # Only digits (else Characters), ten or twelve of them (else Length).
    with :ok <- check_digits(s, [10, 12]) do
      # The twelve-digit form only adds the two century digits in front, so dropping them gives
      # the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
      ten = if byte_size(s) == 12, do: binary_part(s, 2, 10), else: s
      # In the ten-digit form, positions 3-4 are the month and 5-6 the day.
      mm = field(binary_part(ten, 2, 2))
      dd = field(binary_part(ten, 4, 2))
      # A samordningsnummer (coordination number, for people not registered as residents)
      # adds 60 to the day of birth; subtract it to recover the real day.
      dd = if dd > 60, do: dd - 60, else: dd
      # With a four-digit year the full calendar date can be checked, leap years included.
      # With only YY the century is unknown, so just the month and day ranges are checked.
      date_ok =
        if byte_size(s) == 12 do
          is_calendar_date(field(binary_part(s, 0, 4)), mm, dd)
        else
          mm in 1..12 and dd in 1..31
        end

      cond do
        # An impossible date is reported as Date.
        not date_ok -> {:error, :date}
        # The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
        # ten digits; the century digits of the long form are not part of it.
        luhn_valid(ten) -> :ok
        true -> {:error, :checksum}
      end
    end
  end

  defp compact_unchecked(value) do
    # Remove the usual separators, and also "+", which in the printed form replaces "-" for
    # people aged 100 or more and so carries no information the digits need.
    :binary.replace(strip_separators(value), "+", "", [:global])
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

  # True when `digits` (check digit last) passes the Luhn check (ISO/IEC 7812-1).
  defp luhn_valid(digits) do
    is_digits(digits) and
      digits
      |> :binary.bin_to_list()
      |> Enum.reverse()
      |> Enum.with_index()
      |> Enum.map(fn
        {b, i} when rem(i, 2) == 1 ->
          if (b - ?0) * 2 > 9, do: (b - ?0) * 2 - 9, else: (b - ?0) * 2

        {b, _} ->
          b - ?0
      end)
      |> Enum.sum()
      |> rem(10) == 0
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
