defmodule PublicProjects.RomaniaCodNumericPersonal do
  @moduledoc ~S"""
  Validates the Personal Numerical Code (CNP) of Romania (Cod Numeric Personal (CNP)).

  Thirteen digits: a leading sex/century digit (1 male 1900–1999, 2 female 1900–1999, 3 male
  1800–1899, 4 female 1800–1899, 5 male 2000+, 6 female 2000+, 7 male resident, 8 female resident,
  9 foreign citizen); date of birth (YYMMDD); two-digit county code (01–52, or 99 for
  non-Romanians, or 4 followed by a Bucharest sector number); a three-digit serial number; and a
  check digit computed by weighted multiplication with the constant 279146358279 modulo 11
  (remainder 10 maps to 1).

  Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52)
  and a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A
  resident's century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6 the
  2000s); a foreign resident's (7, 8, 9) is not encoded.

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

      iex> PublicProjects.RomaniaCodNumericPersonal.validate("1800101221144")
      :ok
      iex> PublicProjects.RomaniaCodNumericPersonal.validate("§800101221144")
      {:error, :characters}
      iex> PublicProjects.RomaniaCodNumericPersonal.compact("1800101221144")
      "1800101221144"

  This module is the Elixir twin of the Rust crate `romania-cod-numeric-personal`: same rules,
  same error kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A Personal Numerical Code (CNP) (Romania) that has passed `validate/1`, held in its compact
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
    Raised by `PublicProjects.RomaniaCodNumericPersonal.parse!/1` when a value fails validation.
    The `:kind` field is the rule broken; the message is
    `PublicProjects.RomaniaCodNumericPersonal.describe(kind)` and never contains any part of the
    input, so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.RomaniaCodNumericPersonal.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}),
      do: PublicProjects.RomaniaCodNumericPersonal.describe(kind)
  end

  @doc ~S"""
  Validates a Personal Numerical Code (CNP) (Romania). The value is first reduced to its compact
  form; the rules then run in order and the first one broken is returned as `{:error, kind}`.
  Returns `:ok` when every rule passes. A passing value is well formed; it is not proof that the
  identifier was issued.

  ## Examples

      iex> PublicProjects.RomaniaCodNumericPersonal.validate("1800101221144")
      :ok
      iex> PublicProjects.RomaniaCodNumericPersonal.validate("§800101221144")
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

      iex> PublicProjects.RomaniaCodNumericPersonal.valid?("1800101221144")
      true
      iex> PublicProjects.RomaniaCodNumericPersonal.valid?("")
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

      iex> PublicProjects.RomaniaCodNumericPersonal.compact("1800101221144")
      "1800101221144"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.RomaniaCodNumericPersonal.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.RomaniaCodNumericPersonal` struct.

  ## Examples

      iex> PublicProjects.RomaniaCodNumericPersonal.parse("1800101221144")
      {:ok, %PublicProjects.RomaniaCodNumericPersonal{value: "1800101221144"}}
      iex> PublicProjects.RomaniaCodNumericPersonal.parse("§800101221144")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.RomaniaCodNumericPersonal.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.RomaniaCodNumericPersonal.parse!("1800101221144"))
      "1800101221144"
      iex> PublicProjects.RomaniaCodNumericPersonal.parse!("§800101221144")
      ** (PublicProjects.RomaniaCodNumericPersonal.Error) characters that cannot appear in this identifier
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
    # Only digits (else Characters), exactly thirteen (else Length).
    with :ok <- check_digits(s, [13]) do
      # Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
      # d[12] check digit.
      d = digits_of(s)
      # Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
      # Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
      county = field(binary_part(s, 7, 2))
      # Positions 4-5 are the month and 6-7 the day of birth.
      month = field(binary_part(s, 3, 2))
      day = field(binary_part(s, 5, 2))
      # The first digit gives the century for citizens: odd for men, even for women, with
      # 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
      # foreigners) the century is not encoded.
      century =
        case hd(d) do
          c when c in [1, 2] -> 1900
          c when c in [3, 4] -> 1800
          c when c in [5, 6] -> 2000
          _ -> nil
        end

      # With a known century the full date (year from positions 2-3) must exist; without one
      # the month and day only need to exist in some year, 29 February included.
      date_ok = fn ->
        case century do
          nil -> is_month_day(month, day)
          c -> is_calendar_date(c + field(binary_part(s, 1, 2)), month, day)
        end
      end

      cond do
        # The first digit is 1-9; 0 is never used (Structure).
        hd(d) == 0 ->
          {:error, :structure}

        not (county in 1..46 or county == 51 or county == 52) ->
          {:error, :structure}

        # An impossible date is reported as Date.
        not date_ok.() ->
          {:error, :date}

        true ->
          # The check uses the fixed key 279146358279 as weights over the first twelve digits,
          # modulo 11.
          remainder = rem(weighted_sum(d, [2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9]), 11)

          # A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
          # which must match position 13 (else Checksum).
          if if(remainder == 10, do: 1, else: remainder) == Enum.at(d, 12) do
            :ok
          else
            {:error, :checksum}
          end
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

  # The sum of each digit times its weight, over as many digits as there are weights.
  defp weighted_sum(digits, weights) do
    digits |> Enum.zip(weights) |> Enum.map(fn {d, w} -> d * w end) |> Enum.sum()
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
