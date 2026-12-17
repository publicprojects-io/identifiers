## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).
For a CURP that is the value exactly as given, with nothing removed (see Custom normalization
below).

1. **Characters.** `s` must be non-empty and every character must be an ASCII digit, an
   upper-case letter `A` to `Z`, or `Ñ` (U+00D1, the only non-ASCII character allowed); else
   report `Characters`. Lower case (including `ñ`), spaces, dashes and any other punctuation are
   `Characters`.
2. **Length.** The number of **characters** (Unicode scalar values, not bytes) must be 18, else
   report `Length`. `Ñ` counts as one character here even though it is two UTF-8 bytes.
3. **No Ñ.** If `s` contains any non-ASCII character (after step 1 that can only be `Ñ`), report
   `Structure`: RENAPO writes `X` in place of `Ñ`, so a real CURP is plain ASCII. From here `s`
   is all ASCII and positions are byte positions.
4. **Layout.** All of the following must hold, else report `Structure`:
   - `is_upper(s[0..4])`: positions 0 to 3 are upper-case letters (from the names);
   - `is_digits(s[4..10])`: positions 4 to 9 are digits (birth date YYMMDD);
   - `s[10]` is `H`, `M` or `X` (sex);
   - `is_upper(s[11..16])`: positions 11 to 15 are upper-case letters (state of birth and
     internal consonants);
   - `is_upper_alnum(s[16..17])`: position 16 is a digit or upper-case letter (the
     disambiguator);
   - `s[17]` is an ASCII digit (the check digit).
5. **Date.** `is_month_day(field(s[6..8]), field(s[8..10]))` must hold (month at positions 6-7,
   day at 8-9; the year at 4-5 is not used, so 29 February is accepted for any year), else
   report `Date`.
6. **Check digit.** Give each of the first 17 characters its value in the alphabet
   `0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ` (see the table below) and weight position `i` (0 to 16)
   with `18 - i` (18 for the first character down to 2 for the seventeenth). The check
   `(10 - sum mod 10) mod 10` must equal the digit value of `s[17]`, else report `Checksum`.
7. Accept.

### Character values

| Characters | Values |
| --- | --- |
| `0` to `9` | 0 to 9 |
| `A` `B` `C` `D` `E` `F` `G` `H` `I` `J` `K` `L` `M` `N` | 10 11 12 13 14 15 16 17 18 19 20 21 22 23 |
| (`Ñ`, never reached) | 24 |
| `O` `P` `Q` `R` `S` `T` `U` `V` `W` `X` `Y` `Z` | 25 26 27 28 29 30 31 32 33 34 35 36 |

In code: a digit is its value; `A` to `N` is (code - code of `A`) + 10; `O` to `Z` is (code -
code of `A`) + 11.

## Pseudocode

```text
function value(c):
    if c is an ASCII digit: return c - '0'
    if 'A' <= c <= 'N': return (c - 'A') + 10
    return (c - 'A') + 11                      # 'O' to 'Z'

function validate_compact(s):
    if len(s) == 0:
        report Characters                      # Characters
    for each character c in s:
        if not (c is an ASCII digit or 'A' <= c <= 'Z' or c == 'Ñ'):
            report Characters                  # Characters
    if number of characters in s != 18:
        report Length                          # Length
    if s contains a non-ASCII character:
        report Structure                       # Structure
    if not (is_upper(s[0..4]) and is_digits(s[4..10])
            and s[10] in {'H', 'M', 'X'}
            and is_upper(s[11..16]) and is_upper_alnum(s[16..17])
            and s[17] is an ASCII digit):
        report Structure                       # Structure
    if not is_month_day(field(s[6..8]), field(s[8..10])):
        report Date                            # Date
    sum = 0
    for i from 0 to 16:
        sum = sum + value(s[i]) * (18 - i)
    if (10 - (sum mod 10)) mod 10 != s[17] - '0':
        report Checksum                        # Checksum
    accept
```

## Custom normalization

`compact(value)` returns `value` unchanged: no separators, spaces or brackets are removed and no
case is changed. This replaces the default rule, so `GODE-561231...` or a CURP with a space is
reported as `Characters`, and lower-case input is `Characters`.

```text
function compact(value):
    return value
```

## Notes

- Non-ASCII input: any non-ASCII character other than `Ñ` is `Characters` (step 1 runs first).
  An 18-character string containing `Ñ` is `Structure`; with `Ñ` and a character count other
  than 18 it is `Length`. Because length counts characters, `Ñ` adds 1, not 2.
- The year digits (positions 4-5) and the disambiguator are not used for the date, so century is
  unknown and `is_month_day` (which allows 29 February) is used.
- Worked example: `GODE561231HDFRRN00`: month 12, day 31; values G=16 O=25 D=13 E=14 5 6 1 2 3 1
  H=17 D=13 F=15 R=28 R=28 N=23 0 weighted 18 down to 2 sum to 1990; (10 - 0) mod 10 = 0, which
  equals the last digit, so it is accepted.
