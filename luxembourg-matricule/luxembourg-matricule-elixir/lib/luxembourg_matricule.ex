defmodule PublicProjects.LuxembourgMatricule do
  @moduledoc ~S"""
  Validates the National Identification Number (Matricule) of Luxembourg (Numéro d'Identification
  Nationale (Matricule)).

  Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth
  (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check
  digit computed over the first eleven digits; the thirteenth digit is a second, independent check
  digit computed with the Verhoeff algorithm over the first eleven digits.

  Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over the
  first eleven digits, and a Verhoeff check digit over the same eleven digits.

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

      iex> PublicProjects.LuxembourgMatricule.validate("1893 1201 05732")
      :ok
      iex> PublicProjects.LuxembourgMatricule.validate("§893 1201 05732")
      {:error, :characters}
      iex> PublicProjects.LuxembourgMatricule.compact("1893 1201 05732")
      "1893120105732"

  This module is the Elixir twin of the Rust crate `luxembourg-matricule`: same rules, same error
  kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A National Identification Number (Matricule) (Luxembourg) that has passed `validate/1`, held in
  its compact form. Make one with `parse/1` or `parse!/1`; two spellings of one identifier give
  equal structs.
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
    Raised by `PublicProjects.LuxembourgMatricule.parse!/1` when a value fails validation. The
    `:kind` field is the rule broken; the message is
    `PublicProjects.LuxembourgMatricule.describe(kind)` and never contains any part of the input,
    so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.LuxembourgMatricule.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}), do: PublicProjects.LuxembourgMatricule.describe(kind)
  end

  @doc ~S"""
  Validates a National Identification Number (Matricule) (Luxembourg). The value is first reduced
  to its compact form; the rules then run in order and the first one broken is returned as
  `{:error, kind}`. Returns `:ok` when every rule passes. A passing value is well formed; it is
  not proof that the identifier was issued.

  ## Examples

      iex> PublicProjects.LuxembourgMatricule.validate("1893 1201 05732")
      :ok
      iex> PublicProjects.LuxembourgMatricule.validate("§893 1201 05732")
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

      iex> PublicProjects.LuxembourgMatricule.valid?("1893 1201 05732")
      true
      iex> PublicProjects.LuxembourgMatricule.valid?("")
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

      iex> PublicProjects.LuxembourgMatricule.compact("1893 1201 05732")
      "1893120105732"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.LuxembourgMatricule.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.LuxembourgMatricule` struct.

  ## Examples

      iex> PublicProjects.LuxembourgMatricule.parse("1893 1201 05732")
      {:ok, %PublicProjects.LuxembourgMatricule{value: "1893120105732"}}
      iex> PublicProjects.LuxembourgMatricule.parse("§893 1201 05732")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.LuxembourgMatricule.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.LuxembourgMatricule.parse!("1893 1201 05732"))
      "1893120105732"
      iex> PublicProjects.LuxembourgMatricule.parse!("§893 1201 05732")
      ** (PublicProjects.LuxembourgMatricule.Error) characters that cannot appear in this identifier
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
    # Only digits (else Characters), exactly thirteen (else Length).
    with :ok <- check_digits(s, [13]) do
      # Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
      # date must exist (else Date).
      if not is_calendar_date(
           field(binary_part(s, 0, 4)),
           field(binary_part(s, 4, 2)),
           field(binary_part(s, 6, 2))
         ) do
        {:error, :date}
      else
        # Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
        # together must pass the Luhn test.
        luhn = luhn_valid(binary_part(s, 0, 12))
        # Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
        # digit), so it is tested on those eleven followed by the last digit.
        verhoeff = verhoeff_valid(binary_part(s, 0, 11) <> binary_part(s, 12, 1))
        # Both check digits must hold; either failing is Checksum.
        if luhn and verhoeff, do: :ok, else: {:error, :checksum}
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

  # True when `digits` (check digit last) passes the Verhoeff check.
  @verhoeff_d {
    {0, 1, 2, 3, 4, 5, 6, 7, 8, 9},
    {1, 2, 3, 4, 0, 6, 7, 8, 9, 5},
    {2, 3, 4, 0, 1, 7, 8, 9, 5, 6},
    {3, 4, 0, 1, 2, 8, 9, 5, 6, 7},
    {4, 0, 1, 2, 3, 9, 5, 6, 7, 8},
    {5, 9, 8, 7, 6, 0, 4, 3, 2, 1},
    {6, 5, 9, 8, 7, 1, 0, 4, 3, 2},
    {7, 6, 5, 9, 8, 2, 1, 0, 4, 3},
    {8, 7, 6, 5, 9, 3, 2, 1, 0, 4},
    {9, 8, 7, 6, 5, 4, 3, 2, 1, 0}
  }
  @verhoeff_p {
    {0, 1, 2, 3, 4, 5, 6, 7, 8, 9},
    {1, 5, 7, 6, 2, 8, 3, 0, 9, 4},
    {5, 8, 0, 3, 7, 9, 6, 1, 4, 2},
    {8, 9, 1, 6, 0, 4, 3, 5, 2, 7},
    {9, 4, 5, 3, 1, 2, 6, 8, 7, 0},
    {4, 2, 8, 6, 5, 7, 3, 9, 0, 1},
    {2, 7, 9, 3, 8, 0, 6, 4, 1, 5},
    {7, 0, 4, 6, 9, 1, 3, 2, 5, 8}
  }
  defp verhoeff_valid(digits) do
    is_digits(digits) and
      digits
      |> :binary.bin_to_list()
      |> Enum.reverse()
      |> Enum.with_index()
      |> Enum.reduce(0, fn {b, i}, c ->
        elem(elem(@verhoeff_d, c), elem(elem(@verhoeff_p, rem(i, 8)), b - ?0))
      end) == 0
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
