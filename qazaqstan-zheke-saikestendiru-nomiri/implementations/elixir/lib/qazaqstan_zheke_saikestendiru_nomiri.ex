defmodule PublicProjects.QazaqstanZhekeSaikestendiruNomiri do
  @moduledoc ~S"""
  Validates the Individual Identification Number (IIN) of Kazakhstan (Жеке сәйкестендіру нөмірі,
  ЖСН (Jeke säikestendıru nömırı)).

  Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and
  a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11,
  modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it
  is 10 again the number is not issued.

  Twelve digits: YYMMDD, a century-and-sex digit 1 to 6 (1 and 2 the 1800s, 3 and 4 the 1900s, 5
  and 6 the 2000s), four more digits, and a check: the first eleven digits times 1 to 11 modulo
  11, or when that is 10 times 3 to 11, 1, 2 modulo 11; a check of 10 again is never issued.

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

      iex> PublicProjects.QazaqstanZhekeSaikestendiruNomiri.validate("950101300016")
      :ok
      iex> PublicProjects.QazaqstanZhekeSaikestendiruNomiri.validate("§50101300016")
      {:error, :characters}
      iex> PublicProjects.QazaqstanZhekeSaikestendiruNomiri.compact("950101300016")
      "950101300016"

  This module is the Elixir twin of the Rust crate `qazaqstan-zheke-saikestendiru-nomiri`: same
  rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A Individual Identification Number (IIN) (Kazakhstan) that has passed `validate/1`, held in its
  compact form. Make one with `parse/1` or `parse!/1`; two spellings of one identifier give equal
  structs.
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
    Raised by `PublicProjects.QazaqstanZhekeSaikestendiruNomiri.parse!/1` when a value fails
    validation. The `:kind` field is the rule broken; the message is
    `PublicProjects.QazaqstanZhekeSaikestendiruNomiri.describe(kind)` and never contains any part
    of the input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.QazaqstanZhekeSaikestendiruNomiri.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}),
      do: PublicProjects.QazaqstanZhekeSaikestendiruNomiri.describe(kind)
  end

  @doc ~S"""
  Validates a Individual Identification Number (IIN) (Kazakhstan). The value is first reduced to
  its compact form; the rules then run in order and the first one broken is returned as `{:error,
  kind}`. Returns `:ok` when every rule passes. A passing value is well formed; it is not proof
  that the identifier was issued.

  ## Examples

      iex> PublicProjects.QazaqstanZhekeSaikestendiruNomiri.validate("950101300016")
      :ok
      iex> PublicProjects.QazaqstanZhekeSaikestendiruNomiri.validate("§50101300016")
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

      iex> PublicProjects.QazaqstanZhekeSaikestendiruNomiri.valid?("950101300016")
      true
      iex> PublicProjects.QazaqstanZhekeSaikestendiruNomiri.valid?("")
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

      iex> PublicProjects.QazaqstanZhekeSaikestendiruNomiri.compact("950101300016")
      "950101300016"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.QazaqstanZhekeSaikestendiruNomiri.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.QazaqstanZhekeSaikestendiruNomiri` struct.

  ## Examples

      iex> PublicProjects.QazaqstanZhekeSaikestendiruNomiri.parse("950101300016")
      {:ok, %PublicProjects.QazaqstanZhekeSaikestendiruNomiri{value: "950101300016"}}
      iex> PublicProjects.QazaqstanZhekeSaikestendiruNomiri.parse("§50101300016")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.QazaqstanZhekeSaikestendiruNomiri.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.QazaqstanZhekeSaikestendiruNomiri.parse!("950101300016"))
      "950101300016"
      iex> PublicProjects.QazaqstanZhekeSaikestendiruNomiri.parse!("§50101300016")
      ** (PublicProjects.QazaqstanZhekeSaikestendiruNomiri.Error) characters that cannot appear in this identifier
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
