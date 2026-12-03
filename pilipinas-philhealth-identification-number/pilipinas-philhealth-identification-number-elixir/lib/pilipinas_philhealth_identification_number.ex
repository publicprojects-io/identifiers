defmodule PublicProjects.PilipinasPhilhealthIdentificationNumber do
  @moduledoc ~S"""
  Validates the PhilHealth Identification Number (PIN) of Philippines (PhilHealth Identification
  Number (PIN)).

  Twelve-digit number assigned by the Philippine Health Insurance Corporation (PhilHealth) to
  every enrolled member, commonly displayed grouped as NN-NNNNNNNNN-N. No published check-digit
  algorithm; correctness is confirmed against PhilHealth's own membership records.

  Twelve digits. PhilHealth publishes no check-digit algorithm; a number is confirmed only against
  its membership records.

  The rules are tried in order and the first one broken is reported:

  * `:characters`: a character outside the identifier's alphabet, such as a letter where only
    digits belong, a lower-case letter, or a symbol.
  * `:length`: too few or too many characters once separators are removed.

  Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  that passes is well formed; it does not prove that the identifier was issued.

  ## Examples

      iex> PublicProjects.PilipinasPhilhealthIdentificationNumber.validate("12-345678901-2")
      :ok
      iex> PublicProjects.PilipinasPhilhealthIdentificationNumber.validate("§2-345678901-2")
      {:error, :characters}
      iex> PublicProjects.PilipinasPhilhealthIdentificationNumber.compact("12-345678901-2")
      "123456789012"

  This module is the Elixir twin of the Rust crate `pilipinas-philhealth-identification-number`:
  same rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A PhilHealth Identification Number (PIN) (Philippines) that has passed `validate/1`, held in its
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
  * `:date`: An embedded date of birth that is not a real calendar date. Never reported by this
    identifier; it exists so that every identifier package has the same error kinds.
  * `:structure`: Another structural rule of the scheme (an unassigned prefix, a reserved block,
    an impossible serial). Never reported by this identifier; it exists so that every identifier
    package has the same error kinds.
  """
  @type kind :: :characters | :length | :checksum | :date | :structure

  defmodule Error do
    @moduledoc """
    Raised by `PublicProjects.PilipinasPhilhealthIdentificationNumber.parse!/1` when a value fails
    validation. The `:kind` field is the rule broken; the message is
    `PublicProjects.PilipinasPhilhealthIdentificationNumber.describe(kind)` and never contains any
    part of the input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.PilipinasPhilhealthIdentificationNumber.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}),
      do: PublicProjects.PilipinasPhilhealthIdentificationNumber.describe(kind)
  end

  @doc ~S"""
  Validates a PhilHealth Identification Number (PIN) (Philippines). The value is first reduced to
  its compact form; the rules then run in order and the first one broken is returned as `{:error,
  kind}`. Returns `:ok` when every rule passes. A passing value is well formed; it is not proof
  that the identifier was issued.

  ## Examples

      iex> PublicProjects.PilipinasPhilhealthIdentificationNumber.validate("12-345678901-2")
      :ok
      iex> PublicProjects.PilipinasPhilhealthIdentificationNumber.validate("§2-345678901-2")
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

      iex> PublicProjects.PilipinasPhilhealthIdentificationNumber.valid?("12-345678901-2")
      true
      iex> PublicProjects.PilipinasPhilhealthIdentificationNumber.valid?("")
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

      iex> PublicProjects.PilipinasPhilhealthIdentificationNumber.compact("12-345678901-2")
      "123456789012"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.PilipinasPhilhealthIdentificationNumber.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.PilipinasPhilhealthIdentificationNumber` struct.

  ## Examples

      iex> PublicProjects.PilipinasPhilhealthIdentificationNumber.parse("12-345678901-2")
      {:ok, %PublicProjects.PilipinasPhilhealthIdentificationNumber{value: "123456789012"}}
      iex> PublicProjects.PilipinasPhilhealthIdentificationNumber.parse("§2-345678901-2")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.PilipinasPhilhealthIdentificationNumber.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.PilipinasPhilhealthIdentificationNumber.parse!("12-345678901-2"))
      "123456789012"
      iex> PublicProjects.PilipinasPhilhealthIdentificationNumber.parse!("§2-345678901-2")
      ** (PublicProjects.PilipinasPhilhealthIdentificationNumber.Error) characters that cannot appear in this identifier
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
    # Format only: twelve digits. No check digit is applied because PhilHealth publishes none.
    check_digits(s, [12])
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
end
