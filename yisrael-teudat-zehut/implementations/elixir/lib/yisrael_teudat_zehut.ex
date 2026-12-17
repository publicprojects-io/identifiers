defmodule PublicProjects.YisraelTeudatZehut do
  @moduledoc ~S"""
  Validates the Israeli Identity Number of Israel (תעודת זהות (Teudat Zehut)).

  Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check
  digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has
  its own two digits summed, and the total must be a multiple of 10. Every resident registers with
  a Kupat Cholim (statutory health fund) against this number.

  Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's
  digits added, the total divisible by 10.

  The rules are tried in order and the first one broken is reported:

  * `:characters`: a character outside the identifier's alphabet, such as a letter where only
    digits belong, a lower-case letter, or a symbol.
  * `:length`: too few or too many characters once separators are removed.
  * `:checksum`: the check digit or check letter does not match the rest of the number, which
    usually means a typing mistake.

  Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  that passes is well formed; it does not prove that the identifier was issued.

  ## Examples

      iex> PublicProjects.YisraelTeudatZehut.validate("000000018")
      :ok
      iex> PublicProjects.YisraelTeudatZehut.validate("§00000018")
      {:error, :characters}
      iex> PublicProjects.YisraelTeudatZehut.compact("000000018")
      "000000018"

  This module is the Elixir twin of the Rust crate `yisrael-teudat-zehut`: same rules, same error
  kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A Israeli Identity Number (Israel) that has passed `validate/1`, held in its compact form. Make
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
    an impossible serial). Never reported by this identifier; it exists so that every identifier
    package has the same error kinds.
  """
  @type kind :: :characters | :length | :checksum | :date | :structure

  defmodule Error do
    @moduledoc """
    Raised by `PublicProjects.YisraelTeudatZehut.parse!/1` when a value fails validation. The
    `:kind` field is the rule broken; the message is
    `PublicProjects.YisraelTeudatZehut.describe(kind)` and never contains any part of the input,
    so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.YisraelTeudatZehut.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}), do: PublicProjects.YisraelTeudatZehut.describe(kind)
  end

  @doc ~S"""
  Validates a Israeli Identity Number (Israel). The value is first reduced to its compact form;
  the rules then run in order and the first one broken is returned as `{:error, kind}`. Returns
  `:ok` when every rule passes. A passing value is well formed; it is not proof that the
  identifier was issued.

  ## Examples

      iex> PublicProjects.YisraelTeudatZehut.validate("000000018")
      :ok
      iex> PublicProjects.YisraelTeudatZehut.validate("§00000018")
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

      iex> PublicProjects.YisraelTeudatZehut.valid?("000000018")
      true
      iex> PublicProjects.YisraelTeudatZehut.valid?("")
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

      iex> PublicProjects.YisraelTeudatZehut.compact("000000018")
      "000000018"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.YisraelTeudatZehut.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.YisraelTeudatZehut` struct.

  ## Examples

      iex> PublicProjects.YisraelTeudatZehut.parse("000000018")
      {:ok, %PublicProjects.YisraelTeudatZehut{value: "000000018"}}
      iex> PublicProjects.YisraelTeudatZehut.parse("§00000018")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.YisraelTeudatZehut.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.YisraelTeudatZehut.parse!("000000018"))
      "000000018"
      iex> PublicProjects.YisraelTeudatZehut.parse!("§00000018")
      ** (PublicProjects.YisraelTeudatZehut.Error) characters that cannot appear in this identifier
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
    # The full nine-digit form, including leading zeros, is required.
    with :ok <- check_digits(s, [9]) do
      # A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
      total =
        digits_of(s)
        |> Enum.with_index()
        |> Enum.map(fn {v, i} ->
          # Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
          product = v * if(rem(i, 2) == 0, do: 1, else: 2)
          # A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
          if product > 9, do: product - 9, else: product
        end)
        |> Enum.sum()

      # The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
      if rem(total, 10) == 0, do: :ok, else: {:error, :checksum}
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
