defmodule PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao do
  @moduledoc ~S"""
  Validates the ECOWAS Biometric Identity Card Number of Senegal (Numéro de la carte d'identité
  biométrique CEDEAO).

  Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region
  code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not
  published.

  Seventeen digits (Decree 2016-1536), the ECOWAS identity card number: a sex digit (1 male, 2
  female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check
  digit whose algorithm is not published.

  The rules are tried in order and the first one broken is reported:

  * `:characters`: a character outside the identifier's alphabet, such as a letter where only
    digits belong, a lower-case letter, or a symbol.
  * `:length`: too few or too many characters once separators are removed.
  * `:structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block,
    a region code that does not exist, or a serial that is never issued.
  * `:date`: the embedded date of birth is not a real calendar date.

  Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  that passes is well formed; it does not prove that the identifier was issued.

  ## Examples

      iex> PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao.validate("1 01 19800115 12345 6")
      :ok
      iex> PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao.validate("§ 01 19800115 12345 6")
      {:error, :characters}
      iex> PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao.compact("1 01 19800115 12345 6")
      "10119800115123456"

  This module is the Elixir twin of the Rust crate `senegal-carte-d-identite-biometrique-cedeao`:
  same rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A ECOWAS Biometric Identity Card Number (Senegal) that has passed `validate/1`, held in its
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
  * `:checksum`: The check digit or check letter does not match. Never reported by this
    identifier; it exists so that every identifier package has the same error kinds.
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
    Raised by `PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao.parse!/1` when a value fails
    validation. The `:kind` field is the rule broken; the message is
    `PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao.describe(kind)` and never contains any
    part of the input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}),
      do: PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao.describe(kind)
  end

  @doc ~S"""
  Validates a ECOWAS Biometric Identity Card Number (Senegal). The value is first reduced to its
  compact form; the rules then run in order and the first one broken is returned as `{:error,
  kind}`. Returns `:ok` when every rule passes. A passing value is well formed; it is not proof
  that the identifier was issued.

  ## Examples

      iex> PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao.validate("1 01 19800115 12345 6")
      :ok
      iex> PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao.validate("§ 01 19800115 12345 6")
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

      iex> PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao.valid?("1 01 19800115 12345 6")
      true
      iex> PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao.valid?("")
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

      iex> PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao.compact("1 01 19800115 12345 6")
      "10119800115123456"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao` struct.

  ## Examples

      iex> PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao.parse("1 01 19800115 12345 6")
      {:ok, %PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao{value: "10119800115123456"}}
      iex> PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao.parse("§ 01 19800115 12345 6")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao.parse!("1 01 19800115 12345 6"))
      "10119800115123456"
      iex> PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao.parse!("§ 01 19800115 12345 6")
      ** (PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao.Error) characters that cannot appear in this identifier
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
