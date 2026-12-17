defmodule PublicProjects.BharatPermanentAccountNumber do
  @moduledoc ~S"""
  Validates the Permanent Account Number (PAN) of India (Permanent Account Number (PAN)).

  Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter
  for the holder's status (P for an individual), the first letter of the surname or name, a
  four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.

  Ten characters, AAAAA9999A: a three-letter series, a letter for the holder's status (P
  individual, C company, H Hindu undivided family, F firm, A association of persons, T trust, B
  body of individuals, L local authority, J artificial juridical person, G government), the first
  letter of the surname or name, a serial from 0001 to 9999 and a check letter whose algorithm is
  not published.

  The rules are tried in order and the first one broken is reported:

  * `:characters`: a character outside the identifier's alphabet, such as a letter where only
    digits belong, a lower-case letter, or a symbol.
  * `:length`: too few or too many characters once separators are removed.
  * `:structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block,
    a region code that does not exist, or a serial that is never issued.

  Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  that passes is well formed; it does not prove that the identifier was issued.

  ## Examples

      iex> PublicProjects.BharatPermanentAccountNumber.validate("ABCPE1234F")
      :ok
      iex> PublicProjects.BharatPermanentAccountNumber.validate("§BCPE1234F")
      {:error, :characters}
      iex> PublicProjects.BharatPermanentAccountNumber.compact("ABCPE1234F")
      "ABCPE1234F"

  This module is the Elixir twin of the Rust crate `bharat-permanent-account-number`: same rules,
  same error kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A Permanent Account Number (PAN) (India) that has passed `validate/1`, held in its compact form.
  Make one with `parse/1` or `parse!/1`; two spellings of one identifier give equal structs.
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
    Raised by `PublicProjects.BharatPermanentAccountNumber.parse!/1` when a value fails
    validation. The `:kind` field is the rule broken; the message is
    `PublicProjects.BharatPermanentAccountNumber.describe(kind)` and never contains any part of
    the input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.BharatPermanentAccountNumber.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}),
      do: PublicProjects.BharatPermanentAccountNumber.describe(kind)
  end

  @doc ~S"""
  Validates a Permanent Account Number (PAN) (India). The value is first reduced to its compact
  form; the rules then run in order and the first one broken is returned as `{:error, kind}`.
  Returns `:ok` when every rule passes. A passing value is well formed; it is not proof that the
  identifier was issued.

  ## Examples

      iex> PublicProjects.BharatPermanentAccountNumber.validate("ABCPE1234F")
      :ok
      iex> PublicProjects.BharatPermanentAccountNumber.validate("§BCPE1234F")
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

      iex> PublicProjects.BharatPermanentAccountNumber.valid?("ABCPE1234F")
      true
      iex> PublicProjects.BharatPermanentAccountNumber.valid?("")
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

      iex> PublicProjects.BharatPermanentAccountNumber.compact("ABCPE1234F")
      "ABCPE1234F"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.BharatPermanentAccountNumber.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.BharatPermanentAccountNumber` struct.

  ## Examples

      iex> PublicProjects.BharatPermanentAccountNumber.parse("ABCPE1234F")
      {:ok, %PublicProjects.BharatPermanentAccountNumber{value: "ABCPE1234F"}}
      iex> PublicProjects.BharatPermanentAccountNumber.parse("§BCPE1234F")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.BharatPermanentAccountNumber.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.BharatPermanentAccountNumber.parse!("ABCPE1234F"))
      "ABCPE1234F"
      iex> PublicProjects.BharatPermanentAccountNumber.parse!("§BCPE1234F")
      ** (PublicProjects.BharatPermanentAccountNumber.Error) characters that cannot appear in this identifier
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
      # Only digits and upper-case letters may appear.
      not is_upper_alnum(s) ->
        {:error, :characters}

      # A PAN is exactly ten characters.
      byte_size(s) != 10 ->
        {:error, :length}

      # Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
      not (is_upper(binary_part(s, 0, 5)) and is_digits(binary_part(s, 5, 4)) and
               is_upper(binary_part(s, 9, 1))) ->
        {:error, :structure}

      # Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
      # Either failure is Structure. The check letter is not checked.
      :binary.at(s, 3) in ~c"ABCFGHJLPT" and field(binary_part(s, 5, 4)) != 0 ->
        :ok

      true ->
        {:error, :structure}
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

  # True when `s` is non-empty and every byte is an ASCII upper-case letter.
  defp is_upper(s) do
    s != "" and Enum.all?(:binary.bin_to_list(s), &(&1 in ?A..?Z))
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

  # The decimal value of a short all-digit field (a day, a month, a year); saturates at 2^32 - 1.
  defp field(s) do
    min(number(s), 4_294_967_295)
  end
end
