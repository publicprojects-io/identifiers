defmodule PublicProjects.ItaliaCodiceFiscale do
  @moduledoc ~S"""
  Validates the Italian Fiscal Code (CF) of Italy (Codice Fiscale (CF)).

  Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3
  letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40
  for women), place of birth (4-character Belfiore code), and a final check letter. Example:
  RSSMRA62B25E205I.

  Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST),
  the day (plus 40 for a woman), the place code, and a check letter from the odd and even position
  tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read
  back before the date is checked.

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

      iex> PublicProjects.ItaliaCodiceFiscale.validate("RSSMRA85T10A562S")
      :ok
      iex> PublicProjects.ItaliaCodiceFiscale.validate("§SSMRA85T10A562S")
      {:error, :characters}
      iex> PublicProjects.ItaliaCodiceFiscale.compact("RSSMRA85T10A562S")
      "RSSMRA85T10A562S"

  This module is the Elixir twin of the Rust crate `italia-codice-fiscale`: same rules, same error
  kinds, same worked examples. The contract is in `spec/index.md`.
  """

  @enforce_keys [:value]
  defstruct [:value]

  @typedoc """
  A Italian Fiscal Code (CF) (Italy) that has passed `validate/1`, held in its compact form. Make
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
    Raised by `PublicProjects.ItaliaCodiceFiscale.parse!/1` when a value fails validation. The
    `:kind` field is the rule broken; the message is
    `PublicProjects.ItaliaCodiceFiscale.describe(kind)` and never contains any part of the input,
    so it is safe to log.
    """
    defexception [:kind]

    @type t :: %__MODULE__{kind: PublicProjects.ItaliaCodiceFiscale.kind()}

    @impl true
    def message(%__MODULE__{kind: kind}), do: PublicProjects.ItaliaCodiceFiscale.describe(kind)
  end

  @doc ~S"""
  Validates a Italian Fiscal Code (CF) (Italy). The value is first reduced to its compact form;
  the rules then run in order and the first one broken is returned as `{:error, kind}`. Returns
  `:ok` when every rule passes. A passing value is well formed; it is not proof that the
  identifier was issued.

  ## Examples

      iex> PublicProjects.ItaliaCodiceFiscale.validate("RSSMRA85T10A562S")
      :ok
      iex> PublicProjects.ItaliaCodiceFiscale.validate("§SSMRA85T10A562S")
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

      iex> PublicProjects.ItaliaCodiceFiscale.valid?("RSSMRA85T10A562S")
      true
      iex> PublicProjects.ItaliaCodiceFiscale.valid?("")
      false
  """
  @spec valid?(String.t()) :: boolean()
  def valid?(value) when is_binary(value), do: validate(value) == :ok

  @doc ~S"""
  Returns the form that is validated and stored. The identifier as the validator reads it:
  separators removed (removes spaces only); nothing else is touched. It never fails: validation,
  not normalization, decides whether a value is acceptable. Applying it twice gives the same
  result as applying it once.

  ## Examples

      iex> PublicProjects.ItaliaCodiceFiscale.compact("RSSMRA85T10A562S")
      "RSSMRA85T10A562S"
  """
  @spec compact(String.t()) :: String.t()
  def compact(value) when is_binary(value), do: compact_unchecked(value)

  @doc ~S"""
  Returns the fixed, lower-case description of an error kind, the same text as the Rust crate's
  `Display`. It never contains any part of the input.

  ## Examples

      iex> PublicProjects.ItaliaCodiceFiscale.describe(:checksum)
      "the check digit or check letter does not match"
  """
  @spec describe(kind()) :: String.t()
  def describe(:characters), do: "characters that cannot appear in this identifier"

  def describe(:length), do: "the wrong number of characters"

  def describe(:checksum), do: "the check digit or check letter does not match"

  def describe(:date), do: "an embedded date that is not a real calendar date"

  def describe(:structure), do: "a structural rule of the scheme is broken"

  @doc ~S"""
  Validates the identifier and keeps its compact form in a `PublicProjects.ItaliaCodiceFiscale` struct.

  ## Examples

      iex> PublicProjects.ItaliaCodiceFiscale.parse("RSSMRA85T10A562S")
      {:ok, %PublicProjects.ItaliaCodiceFiscale{value: "RSSMRA85T10A562S"}}
      iex> PublicProjects.ItaliaCodiceFiscale.parse("§SSMRA85T10A562S")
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
  Like `parse/1`, but returns the struct itself and raises `PublicProjects.ItaliaCodiceFiscale.Error` when the value
  is not valid.

  ## Examples

      iex> to_string(PublicProjects.ItaliaCodiceFiscale.parse!("RSSMRA85T10A562S"))
      "RSSMRA85T10A562S"
      iex> PublicProjects.ItaliaCodiceFiscale.parse!("§SSMRA85T10A562S")
      ** (PublicProjects.ItaliaCodiceFiscale.Error) characters that cannot appear in this identifier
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

  # Omocodia: when two people would get the same code, digits are replaced (from the right)
  # by these letters, L standing for 0, M for 1, ... V for 9.
  @omocodia ~c"LMNPQRSTUV"
  # Month letters: A January, B February, C March, D April, E May, H June, L July,
  # M August, P September, R October, S November, T December.
  @months ~c"ABCDEHLMPRST"
  # Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
  # value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
  # letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
  # fixed by the decree that defines the code. Even positions use the plain value.
  @odd {1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24,
        23}
  defp validate_compact(s) do
    cond do
      # Only digits and upper-case letters may appear (else Characters).
      not is_upper_alnum(s) ->
        {:error, :characters}

      # Always sixteen characters (else Length).
      byte_size(s) != 16 ->
        {:error, :length}

      true ->
        b = List.to_tuple(:binary.bin_to_list(s))
        upper = fn c -> c in ?A..?Z end
        # A "numeric" position holds a digit or, after omocodia, its replacement letter.
        numeric = fn c -> c in ?0..?9 or c in @omocodia end
        # Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
        # 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
        # A letter where a number belongs, or vice versa, is a Structure error.
        shape =
          Enum.all?(0..5, &upper.(elem(b, &1))) and numeric.(elem(b, 6)) and
            numeric.(elem(b, 7)) and upper.(elem(b, 8)) and numeric.(elem(b, 9)) and
            numeric.(elem(b, 10)) and upper.(elem(b, 11)) and
            Enum.all?(12..14, &numeric.(elem(b, &1))) and upper.(elem(b, 15))

        if not shape do
          {:error, :structure}
        else
          # Read a numeric position back as its digit, undoing any omocodia replacement. The
          # position is always below 10, so the fallback to 0 is never used.
          digit = fn c ->
            case Enum.find_index(@omocodia, &(&1 == c)) do
              nil -> c - ?0
              i -> i
            end
          end

          # Position 9 must be one of the twelve month letters; any other letter is Date.
          month = Enum.find_index(@months, &(&1 == elem(b, 8)))
          # Positions 10-11 are the day of birth.
          day = digit.(elem(b, 9)) * 10 + digit.(elem(b, 10))
          # Women have 40 added to the day (41-71); remove it to get the real day.
          day = if day > 40, do: day - 40, else: day

          cond do
            month == nil ->
              {:error, :date}

            # The year in positions 7-8 has no century, so the month (index + 1) and day only
            # need to exist in some year, 29 February included (else Date).
            not is_month_day(month + 1, day) ->
              {:error, :date}

            true ->
              # Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
              # through the ODD table and even positions (index 1, 3, ...) at their plain value.
              # The check is computed on the characters as written, omocodia letters included.
              sum =
                Enum.sum(
                  for i <- 0..14 do
                    c = elem(b, i)
                    # A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
                    value = if c in ?0..?9, do: c - ?0, else: c - ?A
                    if rem(i, 2) == 0, do: elem(@odd, value), else: value
                  end
                )

              # The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
              if elem(b, 15) - ?A == rem(sum, 26), do: :ok, else: {:error, :checksum}
          end
        end
    end
  end

  defp compact_unchecked(value) do
    # Only spaces are removed; letters are not re-cased, so lower case is reported later.
    :binary.replace(value, " ", "", [:global])
  end

  # -------------------------------------------------------------------------------------------
  # Private helpers. Each identifier package carries its own copy of the helpers it uses, so
  # the packages share no code and have no dependencies.

  # True when `s` is non-empty and every byte is an ASCII digit or upper-case letter.
  defp is_upper_alnum(s) do
    s != "" and Enum.all?(:binary.bin_to_list(s), &(&1 in ?0..?9 or &1 in ?A..?Z))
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
