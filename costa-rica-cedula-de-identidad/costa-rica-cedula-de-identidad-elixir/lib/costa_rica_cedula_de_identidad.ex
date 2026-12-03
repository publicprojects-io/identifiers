defmodule PublicProjects.CostaRicaCedulaDeIdentidad do
  @moduledoc ~S"""
  Validates the Identity Card Number of Costa Rica (Cédula de Identidad (Cédula de Persona
  Física)).

  A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four
  digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the
  leading zeroes padded. It has no check digit, so only the parts and their lengths can be
  checked.

  A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each.
  Written with dashes, each part is checked; written as one number, nine digits (or ten with a
  leading zero) are required. There is no check digit.

  The rules are tried in order and the first one broken is reported:

  * `:characters`: a character outside the identifier's alphabet, such as a letter where only
    digits belong, a lower-case letter, or a symbol.
  * `:length`: too few or too many characters once separators are removed.
  * `:structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block,
    a region code that does not exist, or a serial that is never issued.

  Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  that passes is well formed; it does not prove that the identifier was issued.

  ## Examples

      iex> PublicProjects.CostaRicaCedulaDeIdentidad.validate("1-0613-0584")
      :ok
      iex> PublicProjects.CostaRicaCedulaDeIdentidad.validate("§-0613-0584")
      {:error, :characters}
      iex> PublicProjects.CostaRicaCedulaDeIdentidad.compact("1-0613-0584")
      "106130584"

  This module is the Elixir twin of the Rust crate `costa-rica-cedula-de-identidad`: same rules,
  same error kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A Identity Card Number (Costa Rica) that has passed `validate/1`, held in its compact form. Make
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
    Raised by `PublicProjects.CostaRicaCedulaDeIdentidad.parse!/1` when a value fails validation.
    The `:kind` field is the rule broken; the message is
    `PublicProjects.CostaRicaCedulaDeIdentidad.describe(kind)` and never contains any part of the
    input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.CostaRicaCedulaDeIdentidad.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}),
      do: PublicProjects.CostaRicaCedulaDeIdentidad.describe(kind)
  end

  @doc ~S"""
  Validates a Identity Card Number (Costa Rica). The value is first reduced to its compact form;
  the rules then run in order and the first one broken is returned as `{:error, kind}`. Returns
  `:ok` when every rule passes. A passing value is well formed; it is not proof that the
  identifier was issued.

  ## Examples

      iex> PublicProjects.CostaRicaCedulaDeIdentidad.validate("1-0613-0584")
      :ok
      iex> PublicProjects.CostaRicaCedulaDeIdentidad.validate("§-0613-0584")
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

      iex> PublicProjects.CostaRicaCedulaDeIdentidad.valid?("1-0613-0584")
      true
      iex> PublicProjects.CostaRicaCedulaDeIdentidad.valid?("")
      false
  """
  @spec valid?(String.t()) :: boolean()
  def valid?(value) when is_binary(value), do: validate(value) == :ok

  @doc ~S"""
  Returns the form that is validated and stored. The identifier as the validator reads it:
  separators removed (keeps nothing but digits; the written form P-TTTT-AAAA is checked part by
  part); nothing else is touched. It never fails: validation, not normalization, decides whether a
  value is acceptable. Applying it twice gives the same result as applying it once.

  ## Examples

      iex> PublicProjects.CostaRicaCedulaDeIdentidad.compact("1-0613-0584")
      "106130584"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.CostaRicaCedulaDeIdentidad.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.CostaRicaCedulaDeIdentidad` struct.

  ## Examples

      iex> PublicProjects.CostaRicaCedulaDeIdentidad.parse("1-0613-0584")
      {:ok, %PublicProjects.CostaRicaCedulaDeIdentidad{value: "106130584"}}
      iex> PublicProjects.CostaRicaCedulaDeIdentidad.parse("§-0613-0584")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.CostaRicaCedulaDeIdentidad.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.CostaRicaCedulaDeIdentidad.parse!("1-0613-0584"))
      "106130584"
      iex> PublicProjects.CostaRicaCedulaDeIdentidad.parse!("§-0613-0584")
      ** (PublicProjects.CostaRicaCedulaDeIdentidad.Error) characters that cannot appear in this identifier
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
    # Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
    # (else Length).
    with :ok <- check_digits(s, [9, 10]) do
      # Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
      # with 0 has no place for its extra digit, so it is a Structure error.
      s =
        cond do
          byte_size(s) != 10 -> s
          :binary.at(s, 0) == ?0 -> binary_part(s, 1, 9)
          true -> nil
        end

      cond do
        s == nil -> {:error, :structure}
        # The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
        # is no check digit to apply.
        String.starts_with?(s, "0") -> {:error, :structure}
        true -> :ok
      end
    end
  end

  defp compact_unchecked(value) do
    # Trim white space as Rust's str trim does (the Unicode White_Space set): leading white
    # space is dropped, then the run of digits and dashes that follows is the dashed-layout
    # candidate, which counts only when nothing but white space comes after it.
    {core, tail} = cr_split_core(cr_trim_leading(value), "")
    # Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
    parts = if cr_all_white_space(tail), do: String.split(core, "-"), else: []

    # Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
    # at most four digits each (the leading zeros are often omitted when written).
    case parts do
      [p, t, a] ->
        if is_digits(p) and is_digits(t) and is_digits(a) and byte_size(p) == 1 and
             byte_size(t) <= 4 and byte_size(a) <= 4 do
          # Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
          p <> String.pad_leading(t, 4, "0") <> String.pad_leading(a, 4, "0")
        else
          strip_separators(value)
        end

      # Any other written form: just remove separators and let validate_compact judge it.
      _ ->
        strip_separators(value)
    end
  end

  # The Unicode White_Space code points, the set Rust's char is_whitespace (and so str trim) uses.
  defp cr_white_space?(c) do
    c in 0x09..0x0D or c in [0x20, 0x85, 0xA0, 0x1680] or c in 0x2000..0x200A or
      c in [0x2028, 0x2029, 0x202F, 0x205F, 0x3000]
  end

  # The value without its leading white space (an invalid UTF-8 byte stops the scan).
  defp cr_trim_leading(<<c::utf8, rest::binary>> = value) do
    if cr_white_space?(c), do: cr_trim_leading(rest), else: value
  end

  defp cr_trim_leading(value), do: value

  # Splits off the leading run of digits and dashes: {run, what follows}.
  defp cr_split_core(<<b, rest::binary>>, acc) when b in ?0..?9 or b == ?- do
    cr_split_core(rest, acc <> <<b>>)
  end

  defp cr_split_core(rest, acc), do: {acc, rest}

  # True when the binary is nothing but white space (so trimming removes all of it).
  defp cr_all_white_space(<<c::utf8, rest::binary>>) do
    cr_white_space?(c) and cr_all_white_space(rest)
  end

  defp cr_all_white_space(<<>>), do: true
  defp cr_all_white_space(_), do: false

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
