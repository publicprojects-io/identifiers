defmodule PublicProjects.SingaporeNationalRegistrationIdentityCard do
  @moduledoc ~S"""
  Validates the National Registration Identity Card Number (NRIC) / Foreign Identification Number
  (FIN) of Singapore (National Registration Identity Card Number (NRIC) / Foreign Identification
  Number (FIN)).

  One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term
  foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check
  letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the
  products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and
  mapping (10 - remainder) through a lookup table to a letter.

  A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven
  digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up
  in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).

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

      iex> PublicProjects.SingaporeNationalRegistrationIdentityCard.validate("S1234567D")
      :ok
      iex> PublicProjects.SingaporeNationalRegistrationIdentityCard.validate("§1234567D")
      {:error, :characters}
      iex> PublicProjects.SingaporeNationalRegistrationIdentityCard.compact("S1234567D")
      "S1234567D"

  This module is the Elixir twin of the Rust crate
  `singapore-national-registration-identity-card`: same rules, same error kinds, same worked
  examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN)
  (Singapore) that has passed `validate/1`, held in its compact form. Make one with `parse/1` or
  `parse!/1`; two spellings of one identifier give equal structs.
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
    Raised by `PublicProjects.SingaporeNationalRegistrationIdentityCard.parse!/1` when a value
    fails validation. The `:kind` field is the rule broken; the message is
    `PublicProjects.SingaporeNationalRegistrationIdentityCard.describe(kind)` and never contains
    any part of the input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.SingaporeNationalRegistrationIdentityCard.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}),
      do: PublicProjects.SingaporeNationalRegistrationIdentityCard.describe(kind)
  end

  @doc ~S"""
  Validates a National Registration Identity Card Number (NRIC) / Foreign Identification Number
  (FIN) (Singapore). The value is first reduced to its compact form; the rules then run in order
  and the first one broken is returned as `{:error, kind}`. Returns `:ok` when every rule passes.
  A passing value is well formed; it is not proof that the identifier was issued.

  ## Examples

      iex> PublicProjects.SingaporeNationalRegistrationIdentityCard.validate("S1234567D")
      :ok
      iex> PublicProjects.SingaporeNationalRegistrationIdentityCard.validate("§1234567D")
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

      iex> PublicProjects.SingaporeNationalRegistrationIdentityCard.valid?("S1234567D")
      true
      iex> PublicProjects.SingaporeNationalRegistrationIdentityCard.valid?("")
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

      iex> PublicProjects.SingaporeNationalRegistrationIdentityCard.compact("S1234567D")
      "S1234567D"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.SingaporeNationalRegistrationIdentityCard.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.SingaporeNationalRegistrationIdentityCard` struct.

  ## Examples

      iex> PublicProjects.SingaporeNationalRegistrationIdentityCard.parse("S1234567D")
      {:ok, %PublicProjects.SingaporeNationalRegistrationIdentityCard{value: "S1234567D"}}
      iex> PublicProjects.SingaporeNationalRegistrationIdentityCard.parse("§1234567D")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.SingaporeNationalRegistrationIdentityCard.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.SingaporeNationalRegistrationIdentityCard.parse!("S1234567D"))
      "S1234567D"
      iex> PublicProjects.SingaporeNationalRegistrationIdentityCard.parse!("§1234567D")
      ** (PublicProjects.SingaporeNationalRegistrationIdentityCard.Error) characters that cannot appear in this identifier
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
      # Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
      not is_upper_alnum(s) ->
        {:error, :characters}

      # Prefix letter, seven digits and check letter: nine characters.
      byte_size(s) != 9 ->
        {:error, :length}

      true ->
        b0 = :binary.at(s, 0)
        b8 = :binary.at(s, 8)
        # Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
        # F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
        # position 9 is a letter. Characters in the wrong places are Structure.
        if b0 not in [?S, ?T, ?F, ?G] or not is_digits(binary_part(s, 1, 7)) or b8 not in ?A..?Z do
          {:error, :structure}
        else
          # The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
          # from the 1900s series (S and F) for the same seven digits.
          offset = if b0 in [?T, ?G], do: 4, else: 0
          # The seven digits are weighted 2 7 6 5 4 3 2 from the left.
          sum = weighted_sum(digits_of(binary_part(s, 1, 7)), [2, 7, 6, 5, 4, 3, 2]) + offset
          # The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
          # (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
          table = if b0 in [?S, ?T], do: "JZIHGFEDCBA", else: "XWUTRQPNMLK"
          # The looked-up letter must equal the ninth character, else Checksum.
          if :binary.at(table, rem(sum, 11)) == b8, do: :ok, else: {:error, :checksum}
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
