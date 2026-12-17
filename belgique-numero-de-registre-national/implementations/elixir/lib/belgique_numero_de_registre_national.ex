defmodule PublicProjects.BelgiqueNumeroDeRegistreNational do
  @moduledoc ~S"""
  Validates the National Register Number (NRN) of Belgium (Numéro de Registre National /
  Rijksregisternummer (NRN)).

  Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial
  ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.

  Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check
  equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in
  2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed
  for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is
  never issued.

  The rules are tried in order and the first one broken is reported:

  * `:characters`: a character outside the identifier's alphabet, such as a letter where only
    digits belong, a lower-case letter, or a symbol.
  * `:length`: too few or too many characters once separators are removed.
  * `:date`: the embedded date of birth is not a real calendar date.
  * `:structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block,
    a region code that does not exist, or a serial that is never issued.
  * `:checksum`: the check digit or check letter does not match the rest of the number, which
    usually means a typing mistake.

  Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  that passes is well formed; it does not prove that the identifier was issued.

  ## Examples

      iex> PublicProjects.BelgiqueNumeroDeRegistreNational.validate("85.07.30-033.28")
      :ok
      iex> PublicProjects.BelgiqueNumeroDeRegistreNational.validate("§5.07.30-033.28")
      {:error, :characters}
      iex> PublicProjects.BelgiqueNumeroDeRegistreNational.compact("85.07.30-033.28")
      "85073003328"

  This module is the Elixir twin of the Rust crate `belgique-numero-de-registre-national`: same
  rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A National Register Number (NRN) (Belgium) that has passed `validate/1`, held in its compact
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
    Raised by `PublicProjects.BelgiqueNumeroDeRegistreNational.parse!/1` when a value fails
    validation. The `:kind` field is the rule broken; the message is
    `PublicProjects.BelgiqueNumeroDeRegistreNational.describe(kind)` and never contains any part
    of the input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.BelgiqueNumeroDeRegistreNational.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}),
      do: PublicProjects.BelgiqueNumeroDeRegistreNational.describe(kind)
  end

  @doc ~S"""
  Validates a National Register Number (NRN) (Belgium). The value is first reduced to its compact
  form; the rules then run in order and the first one broken is returned as `{:error, kind}`.
  Returns `:ok` when every rule passes. A passing value is well formed; it is not proof that the
  identifier was issued.

  ## Examples

      iex> PublicProjects.BelgiqueNumeroDeRegistreNational.validate("85.07.30-033.28")
      :ok
      iex> PublicProjects.BelgiqueNumeroDeRegistreNational.validate("§5.07.30-033.28")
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

      iex> PublicProjects.BelgiqueNumeroDeRegistreNational.valid?("85.07.30-033.28")
      true
      iex> PublicProjects.BelgiqueNumeroDeRegistreNational.valid?("")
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

      iex> PublicProjects.BelgiqueNumeroDeRegistreNational.compact("85.07.30-033.28")
      "85073003328"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.BelgiqueNumeroDeRegistreNational.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.BelgiqueNumeroDeRegistreNational` struct.

  ## Examples

      iex> PublicProjects.BelgiqueNumeroDeRegistreNational.parse("85.07.30-033.28")
      {:ok, %PublicProjects.BelgiqueNumeroDeRegistreNational{value: "85073003328"}}
      iex> PublicProjects.BelgiqueNumeroDeRegistreNational.parse("§5.07.30-033.28")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.BelgiqueNumeroDeRegistreNational.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.BelgiqueNumeroDeRegistreNational.parse!("85.07.30-033.28"))
      "85073003328"
      iex> PublicProjects.BelgiqueNumeroDeRegistreNational.parse!("§5.07.30-033.28")
      ** (PublicProjects.BelgiqueNumeroDeRegistreNational.Error) characters that cannot appear in this identifier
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
      # Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
      month = field(binary_part(s, 2, 2))
      day = field(binary_part(s, 4, 2))

      cond do
        # Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
        # people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
        # month, giving 20-32 or 40-52. Any other month value is a Date error.
        month > 12 and month not in 20..32 and month not in 40..52 ->
          {:error, :date}

        # The day may be 00 (unknown) but never above 31. The month/day pair is not checked
        # against a calendar because of these placeholder values.
        day > 31 ->
          {:error, :date}

        # Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
        # which is a Structure error rather than a date or checksum problem.
        field(binary_part(s, 6, 3)) == 0 ->
          {:error, :structure}

        true ->
          # Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
          check = number(binary_part(s, 9, 2))
          base = number(binary_part(s, 0, 9))
          # The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
          expected = fn n -> 97 - rem(n, 97) end
          # For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
          # is the same as adding 2,000,000,000. The century is not written anywhere else, so the
          # number is valid if either form matches; neither matching is a Checksum error.
          if check == expected.(base) or check == expected.(2_000_000_000 + base) do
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
end
