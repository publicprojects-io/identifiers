defmodule PublicProjects.EspanaCodigoDeIdentificacionFiscal do
  @moduledoc ~S"""
  Validates the Tax Identification Number of Spain (Código de Identificación Fiscal (CIF) / Número
  de Identificación Fiscal (NIF)).

  Nine characters: eight digits plus a control letter (the letters I, Ñ, O, and U are not used).
  Example: 99111222J. For Spanish citizens the NIF equals the DNI; foreign residents use the NIE
  (leading letter X, Y, or Z). Since 2008 the CIF form is reserved for legal entities, while NIF
  designates natural persons.

  Eight digits and a control letter: the number modulo 23 looked up in TRWAGMYFPDXBNJZSQVHLCKE (so
  the letters I, Ñ, O and U are never used). Upper case; a foreigner's NIE and a company's CIF
  have other shapes and are not covered.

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

      iex> PublicProjects.EspanaCodigoDeIdentificacionFiscal.validate("12345678Z")
      :ok
      iex> PublicProjects.EspanaCodigoDeIdentificacionFiscal.validate("§2345678Z")
      {:error, :characters}
      iex> PublicProjects.EspanaCodigoDeIdentificacionFiscal.compact("12345678Z")
      "12345678Z"

  This module is the Elixir twin of the Rust crate `espana-codigo-de-identificacion-fiscal`: same
  rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A Tax Identification Number (Spain) that has passed `validate/1`, held in its compact form. Make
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
    Raised by `PublicProjects.EspanaCodigoDeIdentificacionFiscal.parse!/1` when a value fails
    validation. The `:kind` field is the rule broken; the message is
    `PublicProjects.EspanaCodigoDeIdentificacionFiscal.describe(kind)` and never contains any part
    of the input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.EspanaCodigoDeIdentificacionFiscal.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}),
      do: PublicProjects.EspanaCodigoDeIdentificacionFiscal.describe(kind)
  end

  @doc ~S"""
  Validates a Tax Identification Number (Spain). The value is first reduced to its compact form;
  the rules then run in order and the first one broken is returned as `{:error, kind}`. Returns
  `:ok` when every rule passes. A passing value is well formed; it is not proof that the
  identifier was issued.

  ## Examples

      iex> PublicProjects.EspanaCodigoDeIdentificacionFiscal.validate("12345678Z")
      :ok
      iex> PublicProjects.EspanaCodigoDeIdentificacionFiscal.validate("§2345678Z")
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

      iex> PublicProjects.EspanaCodigoDeIdentificacionFiscal.valid?("12345678Z")
      true
      iex> PublicProjects.EspanaCodigoDeIdentificacionFiscal.valid?("")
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

      iex> PublicProjects.EspanaCodigoDeIdentificacionFiscal.compact("12345678Z")
      "12345678Z"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.EspanaCodigoDeIdentificacionFiscal.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.EspanaCodigoDeIdentificacionFiscal` struct.

  ## Examples

      iex> PublicProjects.EspanaCodigoDeIdentificacionFiscal.parse("12345678Z")
      {:ok, %PublicProjects.EspanaCodigoDeIdentificacionFiscal{value: "12345678Z"}}
      iex> PublicProjects.EspanaCodigoDeIdentificacionFiscal.parse("§2345678Z")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.EspanaCodigoDeIdentificacionFiscal.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.EspanaCodigoDeIdentificacionFiscal.parse!("12345678Z"))
      "12345678Z"
      iex> PublicProjects.EspanaCodigoDeIdentificacionFiscal.parse!("§2345678Z")
      ** (PublicProjects.EspanaCodigoDeIdentificacionFiscal.Error) characters that cannot appear in this identifier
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
      # Only digits and upper-case letters may appear (else Characters).
      not is_upper_alnum(s) ->
        {:error, :characters}

      # Eight digits plus one letter: nine characters (else Length).
      byte_size(s) != 9 ->
        {:error, :length}

      # Positions 1-8 must be digits and position 9 a letter (else Structure).
      not is_digits(binary_part(s, 0, 8)) or :binary.at(s, 8) not in ?A..?Z ->
        {:error, :structure}

      true ->
        # The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
        # I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
        table = "TRWAGMYFPDXBNJZSQVHLCKE"
        # The eight-digit number modulo 23 picks the letter (always below 23, so the fallback
        # to 0 is never used).
        index = rem(number(binary_part(s, 0, 8)), 23)
        # Position 9 must be that letter; otherwise Checksum.
        if :binary.at(table, index) == :binary.at(s, 8), do: :ok, else: {:error, :checksum}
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

  # True when `s` is non-empty and every byte is an ASCII digit or upper-case letter.
  defp is_upper_alnum(s) do
    s != "" and Enum.all?(:binary.bin_to_list(s), &(&1 in ?0..?9 or &1 in ?A..?Z))
  end

  # The decimal value of an all-digit string; long input saturates at 2^64 - 1, as Rust's u64.
  defp number(s) do
    for <<b <- s>>, reduce: 0 do
      n -> min(n * 10 + rem(b + 208, 256), 18_446_744_073_709_551_615)
    end
  end
end
