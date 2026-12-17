defmodule PublicProjects.EcuadorCedulaDeIdentidad do
  @moduledoc ~S"""
  Validates the Identity Card Number of Ecuador (Cédula de Identidad).

  Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit
  below 6 for a natural person, six more digits, and a check digit. The first nine digits are
  multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and
  the check digit brings the sum to the next multiple of 10.

  Ten digits: a province 01 to 24 or 30, a third digit under 6, and a check from weights 2 1 2 1 2
  1 2 1 2 (a product over 9 loses 9) bringing the sum to a multiple of 10.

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

      iex> PublicProjects.EcuadorCedulaDeIdentidad.validate("1710034065")
      :ok
      iex> PublicProjects.EcuadorCedulaDeIdentidad.validate("§710034065")
      {:error, :characters}
      iex> PublicProjects.EcuadorCedulaDeIdentidad.compact("1710034065")
      "1710034065"

  This module is the Elixir twin of the Rust crate `ecuador-cedula-de-identidad`: same rules, same
  error kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A Identity Card Number (Ecuador) that has passed `validate/1`, held in its compact form. Make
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
    Raised by `PublicProjects.EcuadorCedulaDeIdentidad.parse!/1` when a value fails validation.
    The `:kind` field is the rule broken; the message is
    `PublicProjects.EcuadorCedulaDeIdentidad.describe(kind)` and never contains any part of the
    input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.EcuadorCedulaDeIdentidad.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}),
      do: PublicProjects.EcuadorCedulaDeIdentidad.describe(kind)
  end

  @doc ~S"""
  Validates a Identity Card Number (Ecuador). The value is first reduced to its compact form; the
  rules then run in order and the first one broken is returned as `{:error, kind}`. Returns `:ok`
  when every rule passes. A passing value is well formed; it is not proof that the identifier was
  issued.

  ## Examples

      iex> PublicProjects.EcuadorCedulaDeIdentidad.validate("1710034065")
      :ok
      iex> PublicProjects.EcuadorCedulaDeIdentidad.validate("§710034065")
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

      iex> PublicProjects.EcuadorCedulaDeIdentidad.valid?("1710034065")
      true
      iex> PublicProjects.EcuadorCedulaDeIdentidad.valid?("")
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

      iex> PublicProjects.EcuadorCedulaDeIdentidad.compact("1710034065")
      "1710034065"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.EcuadorCedulaDeIdentidad.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.EcuadorCedulaDeIdentidad` struct.

  ## Examples

      iex> PublicProjects.EcuadorCedulaDeIdentidad.parse("1710034065")
      {:ok, %PublicProjects.EcuadorCedulaDeIdentidad{value: "1710034065"}}
      iex> PublicProjects.EcuadorCedulaDeIdentidad.parse("§710034065")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.EcuadorCedulaDeIdentidad.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.EcuadorCedulaDeIdentidad.parse!("1710034065"))
      "1710034065"
      iex> PublicProjects.EcuadorCedulaDeIdentidad.parse!("§710034065")
      ** (PublicProjects.EcuadorCedulaDeIdentidad.Error) characters that cannot appear in this identifier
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
    # A cédula is exactly ten digits.
    with :ok <- check_digits(s, [10]) do
      d = digits_of(s)
      # Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
      # Ecuadorians registered abroad.
      province = field(binary_part(s, 0, 2))
      # Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
      # the RUC numbering). A bad province or third digit is reported as Structure.
      if not ((province >= 1 and province <= 24) or province == 30) or Enum.at(d, 2) > 5 do
        {:error, :structure}
      else
        # Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
        # A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
        sum =
          d
          |> Enum.take(9)
          |> Enum.with_index()
          |> Enum.map(fn {v, i} ->
            # Even positions (first, third, ...) are doubled; odd positions are kept.
            product = v * if(rem(i, 2) == 0, do: 2, else: 1)
            # Reduce a product of 10 to 18 to its digit sum.
            if product > 9, do: product - 9, else: product
          end)
          |> Enum.sum()

        # The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
        if rem(10 - rem(sum, 10), 10) == Enum.at(d, 9), do: :ok, else: {:error, :checksum}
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
