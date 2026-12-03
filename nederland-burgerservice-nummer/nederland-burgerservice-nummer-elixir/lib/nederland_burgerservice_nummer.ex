defmodule PublicProjects.NederlandBurgerserviceNummer do
  @moduledoc ~S"""
  Validates the Citizen Service Number (BSN) of Netherlands (Burgerservicenummer (BSN)).

  Nine-digit citizen service number issued through the Personal Records Database (Basisregistratie
  Personen, BRP); introduced in 2007, validated with a variant of the eleven-test (Luhn-style)
  algorithm, and required for all dealings with the Dutch government.

  Nine digits satisfying the 11-proof (weights 9 to 2 and then -1), and not all zeros.

  The rules are tried in order and the first one broken is reported:

  * `:characters`: a character outside the identifier's alphabet, such as a letter where only
    digits belong, a lower-case letter, or a symbol.
  * `:length`: too few or too many characters once separators are removed.
  * `:checksum`: the check digit or check letter does not match the rest of the number, which
    usually means a typing mistake.

  Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  that passes is well formed; it does not prove that the identifier was issued.

  ## Examples

      iex> PublicProjects.NederlandBurgerserviceNummer.validate("111222333")
      :ok
      iex> PublicProjects.NederlandBurgerserviceNummer.validate("§11222333")
      {:error, :characters}
      iex> PublicProjects.NederlandBurgerserviceNummer.compact("111222333")
      "111222333"

  This module is the Elixir twin of the Rust crate `nederland-burgerservice-nummer`: same rules,
  same error kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A Citizen Service Number (BSN) (Netherlands) that has passed `validate/1`, held in its compact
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
    Raised by `PublicProjects.NederlandBurgerserviceNummer.parse!/1` when a value fails
    validation. The `:kind` field is the rule broken; the message is
    `PublicProjects.NederlandBurgerserviceNummer.describe(kind)` and never contains any part of
    the input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.NederlandBurgerserviceNummer.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}),
      do: PublicProjects.NederlandBurgerserviceNummer.describe(kind)
  end

  @doc ~S"""
  Validates a Citizen Service Number (BSN) (Netherlands). The value is first reduced to its
  compact form; the rules then run in order and the first one broken is returned as `{:error,
  kind}`. Returns `:ok` when every rule passes. A passing value is well formed; it is not proof
  that the identifier was issued.

  ## Examples

      iex> PublicProjects.NederlandBurgerserviceNummer.validate("111222333")
      :ok
      iex> PublicProjects.NederlandBurgerserviceNummer.validate("§11222333")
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

      iex> PublicProjects.NederlandBurgerserviceNummer.valid?("111222333")
      true
      iex> PublicProjects.NederlandBurgerserviceNummer.valid?("")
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

      iex> PublicProjects.NederlandBurgerserviceNummer.compact("111222333")
      "111222333"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.NederlandBurgerserviceNummer.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.NederlandBurgerserviceNummer` struct.

  ## Examples

      iex> PublicProjects.NederlandBurgerserviceNummer.parse("111222333")
      {:ok, %PublicProjects.NederlandBurgerserviceNummer{value: "111222333"}}
      iex> PublicProjects.NederlandBurgerserviceNummer.parse("§11222333")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.NederlandBurgerserviceNummer.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.NederlandBurgerserviceNummer.parse!("111222333"))
      "111222333"
      iex> PublicProjects.NederlandBurgerserviceNummer.parse!("§11222333")
      ** (PublicProjects.NederlandBurgerserviceNummer.Error) characters that cannot appear in this identifier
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
    # Only digits (else Characters), exactly nine (else Length).
    with :ok <- check_digits(s, [9]) do
      # Signed digit values, because the last digit has a negative weight.
      d = digits_of(s)
      # The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
      # ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
      sum =
        d
        |> Enum.zip([9, 8, 7, 6, 5, 4, 3, 2, -1])
        |> Enum.map(fn {a, w} -> a * w end)
        |> Enum.sum()

      # The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
      # issued. Either failure is Checksum.
      if rem(sum, 11) == 0 and sum != 0, do: :ok, else: {:error, :checksum}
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
end
