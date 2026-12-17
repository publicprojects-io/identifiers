defmodule PublicProjects.PeruDocumentoNacionalDeIdentidad do
  @moduledoc ~S"""
  Validates the National Identity Document (DNI) of Peru (Documento Nacional de Identidad (DNI)).

  Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check
  character (10117410-2). The check character is a digit or a letter: multiply the eight digits by
  the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is
  "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

  Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the
  sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r
  of `KJIHGFEDCBA`; either is accepted.

  The rules are tried in order and the first one broken is reported:

  * `:characters`: a character outside the identifier's alphabet, such as a letter where only
    digits belong, a lower-case letter, or a symbol.
  * `:length`: too few or too many characters once separators are removed.
  * `:checksum`: the check digit or check letter does not match the rest of the number, which
    usually means a typing mistake.

  Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  that passes is well formed; it does not prove that the identifier was issued.

  ## Examples

      iex> PublicProjects.PeruDocumentoNacionalDeIdentidad.validate("10117410-2")
      :ok
      iex> PublicProjects.PeruDocumentoNacionalDeIdentidad.validate("§0117410-2")
      {:error, :characters}
      iex> PublicProjects.PeruDocumentoNacionalDeIdentidad.compact("10117410-2")
      "101174102"

  This module is the Elixir twin of the Rust crate `peru-documento-nacional-de-identidad`: same
  rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A National Identity Document (DNI) (Peru) that has passed `validate/1`, held in its compact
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
    an impossible serial). Never reported by this identifier; it exists so that every identifier
    package has the same error kinds.
  """
  @type kind :: :characters | :length | :checksum | :date | :structure

  defmodule Error do
    @moduledoc """
    Raised by `PublicProjects.PeruDocumentoNacionalDeIdentidad.parse!/1` when a value fails
    validation. The `:kind` field is the rule broken; the message is
    `PublicProjects.PeruDocumentoNacionalDeIdentidad.describe(kind)` and never contains any part
    of the input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.PeruDocumentoNacionalDeIdentidad.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}),
      do: PublicProjects.PeruDocumentoNacionalDeIdentidad.describe(kind)
  end

  @doc ~S"""
  Validates a National Identity Document (DNI) (Peru). The value is first reduced to its compact
  form; the rules then run in order and the first one broken is returned as `{:error, kind}`.
  Returns `:ok` when every rule passes. A passing value is well formed; it is not proof that the
  identifier was issued.

  ## Examples

      iex> PublicProjects.PeruDocumentoNacionalDeIdentidad.validate("10117410-2")
      :ok
      iex> PublicProjects.PeruDocumentoNacionalDeIdentidad.validate("§0117410-2")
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

      iex> PublicProjects.PeruDocumentoNacionalDeIdentidad.valid?("10117410-2")
      true
      iex> PublicProjects.PeruDocumentoNacionalDeIdentidad.valid?("")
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

      iex> PublicProjects.PeruDocumentoNacionalDeIdentidad.compact("10117410-2")
      "101174102"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.PeruDocumentoNacionalDeIdentidad.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.PeruDocumentoNacionalDeIdentidad` struct.

  ## Examples

      iex> PublicProjects.PeruDocumentoNacionalDeIdentidad.parse("10117410-2")
      {:ok, %PublicProjects.PeruDocumentoNacionalDeIdentidad{value: "101174102"}}
      iex> PublicProjects.PeruDocumentoNacionalDeIdentidad.parse("§0117410-2")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.PeruDocumentoNacionalDeIdentidad.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.PeruDocumentoNacionalDeIdentidad.parse!("10117410-2"))
      "101174102"
      iex> PublicProjects.PeruDocumentoNacionalDeIdentidad.parse!("§0117410-2")
      ** (PublicProjects.PeruDocumentoNacionalDeIdentidad.Error) characters that cannot appear in this identifier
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
      # Only digits and upper-case letters may appear (the check character can be a letter).
      not is_upper_alnum(s) ->
        {:error, :characters}

      # Eight digits alone, or eight digits plus the check character.
      byte_size(s) != 8 and byte_size(s) != 9 ->
        {:error, :length}

      # The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
      # Characters because the number part allows only digits.
      not is_digits(binary_part(s, 0, 8)) ->
        {:error, :characters}

      # Without the optional check character there is nothing more to verify.
      byte_size(s) == 8 ->
        :ok

      true ->
        # r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
        # the two equivalent check tables below.
        r = rem(weighted_sum(digits_of(binary_part(s, 0, 8)), [3, 2, 7, 6, 5, 4, 3, 2]), 11)
        check = :binary.at(s, 8)
        # The check may be printed as a digit (table 65432110987) or as a letter (table
        # KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
        if :binary.at("65432110987", r) == check or :binary.at("KJIHGFEDCBA", r) == check,
          do: :ok,
          else: {:error, :checksum}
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

  # The value of each byte of an all-digit string, as a list.
  defp digits_of(s) do
    for <<b <- s>>, do: rem(b + 208, 256)
  end

  # The sum of each digit times its weight, over as many digits as there are weights.
  defp weighted_sum(digits, weights) do
    digits |> Enum.zip(weights) |> Enum.map(fn {d, w} -> d * w end) |> Enum.sum()
  end
end
