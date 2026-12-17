defmodule PublicProjects.FranceNumeroDIdentificationAuRepertoire do
  @moduledoc ~S"""
  Validates the French Social Security Number (NIR) of France (Numéro d'Identification au
  Répertoire (NIR)).

  Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire
  National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female),
  year and month of birth, INSEE département and commune of birth, and a serial number; commonly
  called the French social security number.

  Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune,
  order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo
  97, with 2A read as 19 and 2B as 18.

  The rules are tried in order and the first one broken is reported:

  * `:characters`: a character outside the identifier's alphabet, such as a letter where only
    digits belong, a lower-case letter, or a symbol.
  * `:length`: too few or too many characters once separators are removed.
  * `:structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block,
    a region code that does not exist, or a serial that is never issued.
  * `:checksum`: the check digit or check letter does not match the rest of the number, which
    usually means a typing mistake.

  Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  that passes is well formed; it does not prove that the identifier was issued.

  ## Examples

      iex> PublicProjects.FranceNumeroDIdentificationAuRepertoire.validate("2 55 08 14 168 025 38")
      :ok
      iex> PublicProjects.FranceNumeroDIdentificationAuRepertoire.validate("§ 55 08 14 168 025 38")
      {:error, :characters}
      iex> PublicProjects.FranceNumeroDIdentificationAuRepertoire.compact("2 55 08 14 168 025 38")
      "255081416802538"

  This module is the Elixir twin of the Rust crate `france-numero-d-identification-au-repertoire`:
  same rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A French Social Security Number (NIR) (France) that has passed `validate/1`, held in its compact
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
  * `:date`: An embedded date of birth that is not a real calendar date. Never reported by this
    identifier; it exists so that every identifier package has the same error kinds.
  * `:structure`: Another structural rule of the scheme (an unassigned prefix, a reserved block,
    an impossible serial). For this identifier: a rule of the scheme is broken, such as an
    unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
    never issued.
  """
  @type kind :: :characters | :length | :checksum | :date | :structure

  defmodule Error do
    @moduledoc """
    Raised by `PublicProjects.FranceNumeroDIdentificationAuRepertoire.parse!/1` when a value fails
    validation. The `:kind` field is the rule broken; the message is
    `PublicProjects.FranceNumeroDIdentificationAuRepertoire.describe(kind)` and never contains any
    part of the input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.FranceNumeroDIdentificationAuRepertoire.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}),
      do: PublicProjects.FranceNumeroDIdentificationAuRepertoire.describe(kind)
  end

  @doc ~S"""
  Validates a French Social Security Number (NIR) (France). The value is first reduced to its
  compact form; the rules then run in order and the first one broken is returned as `{:error,
  kind}`. Returns `:ok` when every rule passes. A passing value is well formed; it is not proof
  that the identifier was issued.

  ## Examples

      iex> PublicProjects.FranceNumeroDIdentificationAuRepertoire.validate("2 55 08 14 168 025 38")
      :ok
      iex> PublicProjects.FranceNumeroDIdentificationAuRepertoire.validate("§ 55 08 14 168 025 38")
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

      iex> PublicProjects.FranceNumeroDIdentificationAuRepertoire.valid?("2 55 08 14 168 025 38")
      true
      iex> PublicProjects.FranceNumeroDIdentificationAuRepertoire.valid?("")
      false
  """
  @spec valid?(String.t()) :: boolean()
  def valid?(value) when is_binary(value), do: validate(value) == :ok

  @doc ~S"""
  Returns the form that is validated and stored. The identifier as the validator reads it:
  separators removed (also upper-cases nothing; Corsica's 2A and 2B must be upper case); nothing
  else is touched. It never fails: validation, not normalization, decides whether a value is
  acceptable. Applying it twice gives the same result as applying it once.

  ## Examples

      iex> PublicProjects.FranceNumeroDIdentificationAuRepertoire.compact("2 55 08 14 168 025 38")
      "255081416802538"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.FranceNumeroDIdentificationAuRepertoire.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.FranceNumeroDIdentificationAuRepertoire` struct.

  ## Examples

      iex> PublicProjects.FranceNumeroDIdentificationAuRepertoire.parse("2 55 08 14 168 025 38")
      {:ok, %PublicProjects.FranceNumeroDIdentificationAuRepertoire{value: "255081416802538"}}
      iex> PublicProjects.FranceNumeroDIdentificationAuRepertoire.parse("§ 55 08 14 168 025 38")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.FranceNumeroDIdentificationAuRepertoire.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.FranceNumeroDIdentificationAuRepertoire.parse!("2 55 08 14 168 025 38"))
      "255081416802538"
      iex> PublicProjects.FranceNumeroDIdentificationAuRepertoire.parse!("§ 55 08 14 168 025 38")
      ** (PublicProjects.FranceNumeroDIdentificationAuRepertoire.Error) characters that cannot appear in this identifier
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
    cond do
      # The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
      # including lower case, or an empty string, is a Characters error.
      s == "" or not Enum.all?(:binary.bin_to_list(s), &(&1 in ?0..?9 or &1 == ?A or &1 == ?B)) ->
        {:error, :characters}

      # Thirteen-character body plus a two-digit key.
      byte_size(s) != 15 ->
        {:error, :length}

      true ->
        # Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
        # 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
        # may hold a letter.
        department = binary_part(s, 5, 2)

        # Everything before and after the department must be digits, and the department itself
        # either two digits or 2A / 2B; a letter anywhere else is a Structure error.
        if not is_digits(binary_part(s, 0, 5)) or
             not (is_digits(department) or department == "2A" or department == "2B") or
             not is_digits(binary_part(s, 7, 8)) do
          {:error, :structure}
        else
          # For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
          # whole island was department 20), turning the body into a plain 13-digit number.
          body =
            s
            |> binary_part(0, 13)
            |> :binary.replace("2A", "19", [:global])
            |> :binary.replace("2B", "18", [:global])

          # The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
          # taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
          if 97 - modulo(body, 97) == number(binary_part(s, 13, 2)) do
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

  # The decimal value of an all-digit string; long input saturates at 2^64 - 1, as Rust's u64.
  defp number(s) do
    for <<b <- s>>, reduce: 0 do
      n -> min(n * 10 + rem(b + 208, 256), 18_446_744_073_709_551_615)
    end
  end

  # `digits` (an all-digit string) modulo `n`, digit by digit, as the Rust helper computes it.
  defp modulo(digits, n) do
    for <<b <- digits>>, reduce: 0 do
      r -> rem(r * 10 + rem(b + 208, 256), n)
    end
  end
end
