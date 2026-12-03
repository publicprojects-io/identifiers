# Private helper snippets for the Elixir packages, the Elixir twins of ../helpers.rs.
# The generator copies into each package only the snippets its validator uses (and their
# dependencies), so every package is self-contained and shares no code.
# Format: "# ---- name: dep dep ..." then the snippet.
#
# Elixir strings are UTF-8 binaries, the same bytes as Rust's &str, so byte_size(s) and
# :binary.at(s, i) mean exactly what Rust's s.len() and s.as_bytes()[i] mean. The character
# tests below match ASCII bytes only. Arithmetic saturates where Rust's does.

# ---- strip_separators:
# The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
# The separators are ASCII, so working on bytes leaves every multi-byte character intact.
defp strip_separators(value) do
  for <<b <- value>>, b not in [?\s, ?., ?-, ?/], into: "", do: <<b>>
end

# ---- is_digits:
# True when `s` is non-empty and every byte is an ASCII digit.
defp is_digits(s) do
  s != "" and Enum.all?(:binary.bin_to_list(s), &(&1 in ?0..?9))
end

# ---- is_upper:
# True when `s` is non-empty and every byte is an ASCII upper-case letter.
defp is_upper(s) do
  s != "" and Enum.all?(:binary.bin_to_list(s), &(&1 in ?A..?Z))
end

# ---- is_upper_alnum:
# True when `s` is non-empty and every byte is an ASCII digit or upper-case letter.
defp is_upper_alnum(s) do
  s != "" and Enum.all?(:binary.bin_to_list(s), &(&1 in ?0..?9 or &1 in ?A..?Z))
end

# ---- check_digits: is_digits
# Every byte a digit (else :characters), and one of the allowed lengths (else :length).
defp check_digits(s, lengths) do
  cond do
    not is_digits(s) -> {:error, :characters}
    byte_size(s) not in lengths -> {:error, :length}
    true -> :ok
  end
end

# ---- digits_of:
# The value of each byte of an all-digit string, as a list.
defp digits_of(s) do
  for <<b <- s>>, do: rem(b + 208, 256)
end

# ---- number:
# The decimal value of an all-digit string; long input saturates at 2^64 - 1, as Rust's u64.
defp number(s) do
  for <<b <- s>>, reduce: 0 do
    n -> min(n * 10 + rem(b + 208, 256), 18_446_744_073_709_551_615)
  end
end

# ---- field: number
# The decimal value of a short all-digit field (a day, a month, a year); saturates at 2^32 - 1.
defp field(s) do
  min(number(s), 4_294_967_295)
end

# ---- weighted_sum:
# The sum of each digit times its weight, over as many digits as there are weights.
defp weighted_sum(digits, weights) do
  digits |> Enum.zip(weights) |> Enum.map(fn {d, w} -> d * w end) |> Enum.sum()
end

# ---- modulo:
# `digits` (an all-digit string) modulo `n`, digit by digit, as the Rust helper computes it.
defp modulo(digits, n) do
  for <<b <- digits>>, reduce: 0 do
    r -> rem(r * 10 + rem(b + 208, 256), n)
  end
end

# ---- luhn_valid: is_digits
# True when `digits` (check digit last) passes the Luhn check (ISO/IEC 7812-1).
defp luhn_valid(digits) do
  is_digits(digits) and
    digits
    |> :binary.bin_to_list()
    |> Enum.reverse()
    |> Enum.with_index()
    |> Enum.map(fn
      {b, i} when rem(i, 2) == 1 -> if (b - ?0) * 2 > 9, do: (b - ?0) * 2 - 9, else: (b - ?0) * 2
      {b, _} -> b - ?0
    end)
    |> Enum.sum()
    |> rem(10) == 0
end

# ---- verhoeff_valid: is_digits
# True when `digits` (check digit last) passes the Verhoeff check.
@verhoeff_d {
  {0, 1, 2, 3, 4, 5, 6, 7, 8, 9},
  {1, 2, 3, 4, 0, 6, 7, 8, 9, 5},
  {2, 3, 4, 0, 1, 7, 8, 9, 5, 6},
  {3, 4, 0, 1, 2, 8, 9, 5, 6, 7},
  {4, 0, 1, 2, 3, 9, 5, 6, 7, 8},
  {5, 9, 8, 7, 6, 0, 4, 3, 2, 1},
  {6, 5, 9, 8, 7, 1, 0, 4, 3, 2},
  {7, 6, 5, 9, 8, 2, 1, 0, 4, 3},
  {8, 7, 6, 5, 9, 3, 2, 1, 0, 4},
  {9, 8, 7, 6, 5, 4, 3, 2, 1, 0}
}
@verhoeff_p {
  {0, 1, 2, 3, 4, 5, 6, 7, 8, 9},
  {1, 5, 7, 6, 2, 8, 3, 0, 9, 4},
  {5, 8, 0, 3, 7, 9, 6, 1, 4, 2},
  {8, 9, 1, 6, 0, 4, 3, 5, 2, 7},
  {9, 4, 5, 3, 1, 2, 6, 8, 7, 0},
  {4, 2, 8, 6, 5, 7, 3, 9, 0, 1},
  {2, 7, 9, 3, 8, 0, 6, 4, 1, 5},
  {7, 0, 4, 6, 9, 1, 3, 2, 5, 8}
}
defp verhoeff_valid(digits) do
  is_digits(digits) and
    digits
    |> :binary.bin_to_list()
    |> Enum.reverse()
    |> Enum.with_index()
    |> Enum.reduce(0, fn {b, i}, c ->
      elem(elem(@verhoeff_d, c), elem(elem(@verhoeff_p, rem(i, 8)), b - ?0))
    end) == 0
end

# ---- is_calendar_date:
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

# ---- is_month_day: is_calendar_date
# True when month and day could be a real day in some year: February allows 29, because the
# century of a two-digit year is not always known.
defp is_month_day(month, day) do
  is_calendar_date(2000, month, day)
end
