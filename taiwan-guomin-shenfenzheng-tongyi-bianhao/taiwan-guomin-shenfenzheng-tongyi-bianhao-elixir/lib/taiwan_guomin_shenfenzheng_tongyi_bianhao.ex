defmodule PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao do
  @moduledoc ~S"""
  Validates the National Identification Card Number of Taiwan (國民身分證統一編號 (Guómín Shēnfènzhèng
  Tǒngyī Biānhào)).

  One uppercase letter for the household-registration office, then nine digits. The first digit is
  1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a
  check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official
  order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the
  weights 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.

  A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The
  letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the
  eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.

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

      iex> PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.validate("A123456789")
      :ok
      iex> PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.validate("§123456789")
      {:error, :characters}
      iex> PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.compact("A123456789")
      "A123456789"

  This module is the Elixir twin of the Rust crate `taiwan-guomin-shenfenzheng-tongyi-bianhao`:
  same rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A National Identification Card Number (Taiwan) that has passed `validate/1`, held in its compact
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
    Raised by `PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.parse!/1` when a value fails
    validation. The `:kind` field is the rule broken; the message is
    `PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.describe(kind)` and never contains any
    part of the input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}),
      do: PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.describe(kind)
  end

  @doc ~S"""
  Validates a National Identification Card Number (Taiwan). The value is first reduced to its
  compact form; the rules then run in order and the first one broken is returned as `{:error,
  kind}`. Returns `:ok` when every rule passes. A passing value is well formed; it is not proof
  that the identifier was issued.

  ## Examples

      iex> PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.validate("A123456789")
      :ok
      iex> PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.validate("§123456789")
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

      iex> PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.valid?("A123456789")
      true
      iex> PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.valid?("")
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

      iex> PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.compact("A123456789")
      "A123456789"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao` struct.

  ## Examples

      iex> PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.parse("A123456789")
      {:ok, %PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao{value: "A123456789"}}
      iex> PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.parse("§123456789")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.parse!("A123456789"))
      "A123456789"
      iex> PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.parse!("§123456789")
      ** (PublicProjects.TaiwanGuominShenfenzhengTongyiBianhao.Error) characters that cannot appear in this identifier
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
      # Only upper-case letters and digits occur; anything else is Characters.
      not is_upper_alnum(s) ->
        {:error, :characters}

      # One letter and nine digits: ten characters.
      byte_size(s) != 10 ->
        {:error, :length}

      true ->
        b0 = :binary.at(s, 0)
        # Position 1 is the letter of the city or county of first registration. Position 2 is the
        # sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
        # ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
        if b0 not in ?A..?Z or :binary.at(s, 1) not in [?1, ?2, ?8, ?9] or
             not is_digits(binary_part(s, 1, 9)) do
          {:error, :structure}
        else
          # The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
          # and sit out of alphabetical order, I=34 and O=35).
          letters = "ABCDEFGHJKLMNPQRSTUVXYWZIO"
          # The two-digit code for the first letter (its index in that order plus 10).
          position =
            case :binary.match(letters, <<b0>>) do
              {p, _} -> p
              :nomatch -> 0
            end

          code = position + 10
          # The nine digits after the letter: sex digit, seven serial digits, check digit.
          d = digits_of(binary_part(s, 1, 9))

          # Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
          # eight digits, and 1 to the check digit d[8].
          sum =
            div(code, 10) + rem(code, 10) * 9 + weighted_sum(d, [8, 7, 6, 5, 4, 3, 2, 1]) +
              Enum.at(d, 8)

          # The total must be a multiple of 10, else Checksum.
          if rem(sum, 10) == 0, do: :ok, else: {:error, :checksum}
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
