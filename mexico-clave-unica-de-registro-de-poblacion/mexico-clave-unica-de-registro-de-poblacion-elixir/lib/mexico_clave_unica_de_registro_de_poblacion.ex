defmodule PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion do
  @moduledoc ~S"""
  Validates the Unique Population Registry Code (CURP) of Mexico (Clave Única de Registro de
  Población (CURP)).

  Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth:
  first letter of the first surname plus its first internal vowel; first letter of the second
  surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M
  for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from
  each of the first surname, second surname, and given name; then a disambiguating character and a
  trailing check digit. Required to register with IMSS, ISSSTE, and other public health
  institutions.

  Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and
  consonant block, a disambiguating character, and a check digit from the position-weighted (18
  down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.

  The rules are tried in order and the first one broken is reported:

  * `:characters`: a character outside the identifier's alphabet, such as a letter where only
    digits belong, a lower-case letter, or a symbol.
  * `:length`: too few or too many characters once separators are removed.
  * `:structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block,
    a region code that does not exist, or a serial that is never issued.
  * `:date`: the embedded date of birth is not a real calendar date.
  * `:checksum`: the check digit or check letter does not match the rest of the number, which
    usually means a typing mistake.

  Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
  that passes is well formed; it does not prove that the identifier was issued.

  ## Examples

      iex> PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.validate("GODE561231HDFRRN00")
      :ok
      iex> PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.validate("§ODE561231HDFRRN00")
      {:error, :characters}
      iex> PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.compact("GODE561231HDFRRN00")
      "GODE561231HDFRRN00"

  This module is the Elixir twin of the Rust crate `mexico-clave-unica-de-registro-de-poblacion`:
  same rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A Unique Population Registry Code (CURP) (Mexico) that has passed `validate/1`, held in its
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
  * `:checksum`: The check digit or check letter does not match. For this identifier: the check
    digit or check letter does not match the rest of the number, which usually means a typing
    mistake.
  * `:date`: An embedded date of birth that is not a real calendar date. For this identifier: the
    embedded date of birth is not a real calendar date.
  * `:structure`: Another structural rule of the scheme (an unassigned prefix, a reserved block,
    an impossible serial). For this identifier: a rule of the scheme is broken, such as an
    unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
    never issued.
  """
  @type kind :: :characters | :length | :checksum | :date | :structure

  defmodule Error do
    @moduledoc """
    Raised by `PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.parse!/1` when a value fails
    validation. The `:kind` field is the rule broken; the message is
    `PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.describe(kind)` and never contains any
    part of the input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}),
      do: PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.describe(kind)
  end

  @doc ~S"""
  Validates a Unique Population Registry Code (CURP) (Mexico). The value is first reduced to its
  compact form; the rules then run in order and the first one broken is returned as `{:error,
  kind}`. Returns `:ok` when every rule passes. A passing value is well formed; it is not proof
  that the identifier was issued.

  ## Examples

      iex> PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.validate("GODE561231HDFRRN00")
      :ok
      iex> PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.validate("§ODE561231HDFRRN00")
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

      iex> PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.valid?("GODE561231HDFRRN00")
      true
      iex> PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.valid?("")
      false
  """
  @spec valid?(String.t()) :: boolean()
  def valid?(value) when is_binary(value), do: validate(value) == :ok

  @doc ~S"""
  Returns the form that is validated and stored. The identifier as the validator reads it:
  separators removed (none; the value is taken exactly as given); nothing else is touched. It
  never fails: validation, not normalization, decides whether a value is acceptable. Applying it
  twice gives the same result as applying it once.

  ## Examples

      iex> PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.compact("GODE561231HDFRRN00")
      "GODE561231HDFRRN00"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion` struct.

  ## Examples

      iex> PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.parse("GODE561231HDFRRN00")
      {:ok, %PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion{value: "GODE561231HDFRRN00"}}
      iex> PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.parse("§ODE561231HDFRRN00")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.parse!("GODE561231HDFRRN00"))
      "GODE561231HDFRRN00"
      iex> PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.parse!("§ODE561231HDFRRN00")
      ** (PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion.Error) characters that cannot appear in this identifier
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
      # Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
      # else (lower case, spaces, punctuation) is Characters.
      s == "" or
          not Enum.all?(String.codepoints(s), fn c ->
            c == "Ñ" or match?(<<b>> when b in ?0..?9 or b in ?A..?Z, c)
          end) ->
        {:error, :characters}

      # Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
      length(String.codepoints(s)) != 18 ->
        {:error, :length}

      # RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
      # real CURP is plain ASCII; a Ñ is reported as Structure. This also makes byte indexing safe.
      not Enum.all?(:binary.bin_to_list(s), &(&1 < 128)) ->
        {:error, :structure}

      true ->
        b10 = :binary.at(s, 10)
        b17 = :binary.at(s, 17)
        # Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
        # 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
        # consonants of the names (five letters together), 17 a digit or letter that tells apart
        # people with the same data (and marks the century), 18 the check digit.
        shape =
          is_upper(binary_part(s, 0, 4)) and
            is_digits(binary_part(s, 4, 6)) and
            b10 in [?H, ?M, ?X] and
            is_upper(binary_part(s, 11, 5)) and
            is_upper_alnum(binary_part(s, 16, 1)) and
            b17 in ?0..?9

        cond do
          # A character of the right kind in the wrong place is Structure.
          not shape ->
            {:error, :structure}

          # Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
          # here, so 29 February is accepted for any year; an impossible day is Date.
          not is_month_day(field(binary_part(s, 6, 2)), field(binary_part(s, 8, 2))) ->
            {:error, :date}

          true ->
            # Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
            # 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
            value = fn
              c when c in ?0..?9 -> c - ?0
              c when c in ?A..?N -> c - ?A + 10
              c -> c - ?A + 11
            end

            # The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
            sum =
              binary_part(s, 0, 17)
              |> :binary.bin_to_list()
              |> Enum.with_index()
              |> Enum.map(fn {c, i} -> value.(c) * (18 - i) end)
              |> Enum.sum()

            # The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
            if rem(10 - rem(sum, 10), 10) == b17 - ?0, do: :ok, else: {:error, :checksum}
        end
    end
  end

  defp compact_unchecked(value) do
    # A CURP has no separators to strip, so the value is used exactly as given.
    value
  end

  # -------------------------------------------------------------------------------------------
  # Private helpers. Each identifier package carries its own copy of the helpers it uses, so
  # the packages share no code and have no dependencies.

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

  # True when year, month (1 to 12) and day name a real calendar day; the year is a full year.
  defp is_calendar_date(year, month, day) do
    leap = (rem(year, 4) == 0 and rem(year, 100) != 0) or rem(year, 400) == 0

    last =
      case month do
        m when m in [1, 3, 5, 7, 8, 10, 12] -> 31
        m when m in [4, 6, 9, 11] -> 30
        2 -> if leap, do: 29, else: 28
        _ -> 0
      end

    day >= 1 and day <= last
  end

  # True when month and day could be a real day in some year: February allows 29, because the
  # century of a two-digit year is not always known.
  defp is_month_day(month, day) do
    is_calendar_date(2000, month, day)
  end
end
