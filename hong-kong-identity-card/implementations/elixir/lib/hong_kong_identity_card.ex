defmodule PublicProjects.HongKongIdentityCard do
  @moduledoc ~S"""
  Validates the Hong Kong Identity Card Number of Hong Kong (香港身份證號碼).

  One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check
  digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a
  space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the
  check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when
  the result is 10).

  One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single
  letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum
  modulo 11 (10 is A, 11 is 0).

  The rules are tried in order and the first one broken is reported:

  * `:characters`: a character outside the identifier's alphabet, such as a letter where only
    digits belong, a lower-case letter, or a symbol.
  * `:structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block,
    a region code that does not exist, or a serial that is never issued.
  * `:length`: too few or too many characters once separators are removed.
  * `:checksum`: the check digit or check letter does not match the rest of the number, which
    usually means a typing mistake.

  Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  that passes is well formed; it does not prove that the identifier was issued.

  ## Examples

      iex> PublicProjects.HongKongIdentityCard.validate("A123456(3)")
      :ok
      iex> PublicProjects.HongKongIdentityCard.validate("§123456(3)")
      {:error, :characters}
      iex> PublicProjects.HongKongIdentityCard.compact("A123456(3)")
      "A1234563"

  This module is the Elixir twin of the Rust crate `hong-kong-identity-card`: same rules, same
  error kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A Hong Kong Identity Card Number (Hong Kong) that has passed `validate/1`, held in its compact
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
    Raised by `PublicProjects.HongKongIdentityCard.parse!/1` when a value fails validation. The
    `:kind` field is the rule broken; the message is
    `PublicProjects.HongKongIdentityCard.describe(kind)` and never contains any part of the input,
    so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.HongKongIdentityCard.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}), do: PublicProjects.HongKongIdentityCard.describe(kind)
  end

  @doc ~S"""
  Validates a Hong Kong Identity Card Number (Hong Kong). The value is first reduced to its
  compact form; the rules then run in order and the first one broken is returned as `{:error,
  kind}`. Returns `:ok` when every rule passes. A passing value is well formed; it is not proof
  that the identifier was issued.

  ## Examples

      iex> PublicProjects.HongKongIdentityCard.validate("A123456(3)")
      :ok
      iex> PublicProjects.HongKongIdentityCard.validate("§123456(3)")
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

      iex> PublicProjects.HongKongIdentityCard.valid?("A123456(3)")
      true
      iex> PublicProjects.HongKongIdentityCard.valid?("")
      false
  """
  @spec valid?(String.t()) :: boolean()
  def valid?(value) when is_binary(value), do: validate(value) == :ok

  @doc ~S"""
  Returns the form that is validated and stored. The identifier as the validator reads it:
  separators removed (also removes the brackets around the check digit); nothing else is touched.
  It never fails: validation, not normalization, decides whether a value is acceptable. Applying
  it twice gives the same result as applying it once.

  ## Examples

      iex> PublicProjects.HongKongIdentityCard.compact("A123456(3)")
      "A1234563"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.HongKongIdentityCard.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.HongKongIdentityCard` struct.

  ## Examples

      iex> PublicProjects.HongKongIdentityCard.parse("A123456(3)")
      {:ok, %PublicProjects.HongKongIdentityCard{value: "A1234563"}}
      iex> PublicProjects.HongKongIdentityCard.parse("§123456(3)")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.HongKongIdentityCard.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.HongKongIdentityCard.parse!("A123456(3)"))
      "A1234563"
      iex> PublicProjects.HongKongIdentityCard.parse!("§123456(3)")
      ** (PublicProjects.HongKongIdentityCard.Error) characters that cannot appear in this identifier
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
    # Only upper-case letters and digits remain once separators and brackets are removed.
    if not is_upper_alnum(s) do
      {:error, :characters}
    else
      n = byte_size(s)
      # The number of leading letters: one for most cards, two for some later series.
      letters = s |> :binary.bin_to_list() |> Enum.take_while(&(&1 in ?A..?Z)) |> length()
      last = :binary.at(s, n - 1)
      # The layout: one or two letters, then six digits, then the check character (a digit or
      # A for the value 10), so the total length is the letter count plus seven.
      shape =
        letters >= 1 and letters <= 2 and
          n == letters + 7 and
          is_digits(binary_part(s, letters, 6)) and
          (last in ?0..?9 or last == ?A)

      # At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
      if not shape do
        if n >= 8 and n <= 9, do: {:error, :structure}, else: {:error, :length}
      else
        # Letter values: A is 10 through Z at 35.
        letter = fn c -> c - ?A + 10 end
        # The checksum always uses two letter slots. With one letter the empty first slot counts
        # as a space, value 36; with two letters both are converted. b[letters - 1] is the last
        # letter.
        values = [
          if(letters == 1, do: 36, else: letter.(:binary.at(s, 0))),
          letter.(:binary.at(s, letters - 1))
        ]

        # Then the six digits, giving eight values in all.
        values = values ++ digits_of(binary_part(s, letters, 6))
        # The eight values are weighted 9 down to 2 from the left.
        sum = weighted_sum(values, [9, 8, 7, 6, 5, 4, 3, 2])
        # The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
        # 1 to 9 are written as that digit.
        expected =
          case 11 - rem(sum, 11) do
            11 -> ?0
            10 -> ?A
            v -> ?0 + v
          end

        # The computed character must equal the last character, else Checksum.
        if expected == last, do: :ok, else: {:error, :checksum}
      end
    end
  end

  defp compact_unchecked(value) do
    # Remove the usual separators, then the brackets printed around the check digit, so
    # "A123456(3)" becomes "A1234563".
    for <<b <- strip_separators(value)>>, b not in [?(, ?)], into: "", do: <<b>>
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
