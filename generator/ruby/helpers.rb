# Private helper snippets for the Ruby packages, the Ruby twins of ../helpers.rs,
# ../python/helpers.py and ../java/helpers.java. The generator copies into each package only the
# snippets its validator uses (and their dependencies), as private singleton methods of the
# package module, so every package is self-contained and shares no code.
# Format: "# ---- name: dep dep ..." then the snippet.
#
# Every helper gives the same result as its Rust twin for every input, including non-ASCII
# input: the character tests below match ASCII only (explicit ranges, never [[:digit:]] or
# [[:alpha:]], which accept other scripts), as the Rust byte tests do. The package converts its
# input to valid UTF-8 first, and a Ruby String then indexes characters (code points), so a
# validator that has already checked for ASCII can use s.length where Rust uses s.len().

# ---- strip_separators:
# The identifier with its separators (space, dot, dash, slash) removed; nothing else is
# touched.
#
# @param value [String]
# @return [String]
def strip_separators(value)
  value.delete(" ./-")
end

# ---- is_digits:
# True when +s+ is non-empty and every character is an ASCII digit.
#
# @param s [String]
# @return [Boolean]
def is_digits(s)
  s.match?(/\A[0-9]+\z/)
end

# ---- is_upper:
# True when +s+ is non-empty and every character is an ASCII upper-case letter.
#
# @param s [String]
# @return [Boolean]
def is_upper(s)
  s.match?(/\A[A-Z]+\z/)
end

# ---- is_upper_alnum:
# True when +s+ is non-empty and every character is an ASCII digit or upper-case letter.
#
# @param s [String]
# @return [Boolean]
def is_upper_alnum(s)
  s.match?(/\A[0-9A-Z]+\z/)
end

# ---- check_digits: is_digits
# Every character a digit (else +:characters+), and one of the allowed lengths (else
# +:length+); nil when both hold.
#
# @param s [String]
# @param lengths [Array<Integer>]
# @return [Symbol, nil]
def check_digits(s, *lengths)
  return :characters unless is_digits(s)
  return :length unless lengths.include?(s.length)

  nil
end

# ---- digits_of:
# The value of each character of an all-digit string.
#
# @param s [String]
# @return [Array<Integer>]
def digits_of(s)
  s.each_char.map { |c| c.ord - 48 }
end

# ---- number:
# The decimal value of an all-digit string; a value too large for a Rust u64 saturates, as the
# Rust twin's does.
#
# @param s [String]
# @return [Integer]
def number(s)
  s.each_char.reduce(0) { |n, c| [(n * 10) + (c.ord - 48), 18_446_744_073_709_551_615].min }
end

# ---- field: number
# The decimal value of a short all-digit field (a day, a month, a year); saturates at the
# largest Rust u32, as the Rust twin's does.
#
# @param s [String]
# @return [Integer]
def field(s)
  [number(s), 4_294_967_295].min
end

# ---- weighted_sum:
# The sum of each digit times its weight, over as many digits as both lists have.
#
# @param digits [Array<Integer>]
# @param weights [Array<Integer>]
# @return [Integer]
def weighted_sum(digits, weights)
  digits.first(weights.length).each_with_index.sum { |d, i| d * weights[i] }
end

# ---- modulo:
# +digits+ (an all-digit string) modulo +n+, digit by digit, as the Rust twin computes it.
#
# @param digits [String]
# @param n [Integer]
# @return [Integer]
def modulo(digits, n)
  digits.each_char.reduce(0) { |r, c| ((r * 10) + (c.ord - 48)) % n }
end

# ---- luhn_valid: is_digits
# True when +digits+ (check digit last) passes the Luhn check (ISO/IEC 7812-1).
#
# @param digits [String]
# @return [Boolean]
def luhn_valid(digits)
  return false unless is_digits(digits)

  total = 0
  digits.reverse.each_char.with_index do |c, i|
    d = c.ord - 48
    if i.odd?
      d *= 2
      d -= 9 if d > 9
    end
    total += d
  end
  (total % 10).zero?
end

# ---- verhoeff_valid: is_digits
# True when +digits+ (check digit last) passes the Verhoeff check.
#
# @param digits [String]
# @return [Boolean]
def verhoeff_valid(digits)
  mult = [
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
    [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
    [2, 3, 4, 0, 1, 7, 8, 9, 5, 6],
    [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
    [4, 0, 1, 2, 3, 9, 5, 6, 7, 8],
    [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
    [6, 5, 9, 8, 7, 1, 0, 4, 3, 2],
    [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
    [8, 7, 6, 5, 9, 3, 2, 1, 0, 4],
    [9, 8, 7, 6, 5, 4, 3, 2, 1, 0]
  ]
  perm = [
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
    [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
    [5, 8, 0, 3, 7, 9, 6, 1, 4, 2],
    [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
    [9, 4, 5, 3, 1, 2, 6, 8, 7, 0],
    [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
    [2, 7, 9, 3, 8, 0, 6, 4, 1, 5],
    [7, 0, 4, 6, 9, 1, 3, 2, 5, 8]
  ]
  return false unless is_digits(digits)

  c = 0
  digits.reverse.each_char.with_index do |ch, i|
    c = mult[c][perm[i % 8][ch.ord - 48]]
  end
  c.zero?
end

# ---- is_calendar_date:
# True when year, month (1 to 12) and day name a real calendar day; the year is a full year.
#
# @param year [Integer]
# @param month [Integer]
# @param day [Integer]
# @return [Boolean]
def is_calendar_date(year, month, day)
  leap = ((year % 4).zero? && !(year % 100).zero?) || (year % 400).zero?
  last =
    case month
    when 1, 3, 5, 7, 8, 10, 12 then 31
    when 4, 6, 9, 11 then 30
    when 2 then leap ? 29 : 28
    else return false
    end
  day >= 1 && day <= last
end

# ---- is_month_day: is_calendar_date
# True when month and day could be a real day in some year: February allows 29, because the
# century of a two-digit year is not always known.
#
# @param month [Integer]
# @param day [Integer]
# @return [Boolean]
def is_month_day(month, day)
  is_calendar_date(2000, month, day)
end
