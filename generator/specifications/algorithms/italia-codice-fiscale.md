## Steps

The input `s` is the compact form of the value as produced by the custom normalization below
(see also [Normalization](format.md#normalization)).

1. **Characters.** `is_upper_alnum(s)` must hold (non-empty, only ASCII digits and upper-case
   letters), else report `Characters`.
2. **Length.** `len(s)` must be 16, else report `Length` (`s` is ASCII after step 1).
3. **Structure.** A *numeric* character is an ASCII digit or one of the omocodia letters
   `LMNPQRSTUV`. Required: `s[0..6]` upper-case letters; `s[6]`, `s[7]` numeric; `s[8]` an
   upper-case letter; `s[9]`, `s[10]` numeric; `s[11]` an upper-case letter; `s[12]`, `s[13]`,
   `s[14]` numeric; `s[15]` an upper-case letter. Otherwise report `Structure`.
4. **Month.** `s[8]` must be one of the month letters `ABCDEHLMPRST`, else report `Date`;
   `month` is its index in that string plus 1.
5. **Day.** `day = digit(s[9]) * 10 + digit(s[10])`, where `digit(c)` is the index of `c` in
   `LMNPQRSTUV` if it is there, else the digit value of `c`. If `day > 40` (women) subtract 40.
   `is_month_day(month, day)` must hold (the year has no century, so 29 February is always
   allowed), else report `Date`.
6. **Check letter.** Over `s[0]` to `s[14]` as written (omocodia letters are not converted),
   with `value(c)` = digit value for a digit, `c - 'A'` (0 to 25) for a letter: sum `ODD[value]`
   at even indexes (0, 2, ..., 14) and `value` at odd indexes (1, 3, ..., 13). `sum mod 26`
   must equal `s[15] - 'A'`, else report `Checksum`.
7. Accept.

## Pseudocode

```text
function validate_compact(s):
    OMOCODIA = "LMNPQRSTUV"
    MONTHS = "ABCDEHLMPRST"
    ODD = [1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23]
    if not is_upper_alnum(s):
        report Characters                                      # Characters
    if len(s) != 16:
        report Length                                          # Length
    numeric(c) = c is an ASCII digit or c in OMOCODIA
    upper(c) = c in "A".."Z"
    if not (upper(s[0]) and ... and upper(s[5])
            and numeric(s[6]) and numeric(s[7]) and upper(s[8])
            and numeric(s[9]) and numeric(s[10]) and upper(s[11])
            and numeric(s[12]) and numeric(s[13]) and numeric(s[14]) and upper(s[15])):
        report Structure                                       # Structure
    digit(c) = index of c in OMOCODIA if c in OMOCODIA else c - '0'
    if s[8] not in MONTHS:
        report Date                                            # Date
    month = index of s[8] in MONTHS + 1
    day = digit(s[9]) * 10 + digit(s[10])
    if day > 40: day = day - 40
    if not is_month_day(month, day):
        report Date                                            # Date
    sum = 0
    for i in 0..15:
        value = s[i] - '0' if s[i] is a digit else s[i] - 'A'
        sum = sum + (ODD[value] if i mod 2 == 0 else value)
    if s[15] - 'A' != sum mod 26:
        report Checksum                                        # Checksum
    accept
```

## Custom normalization

`compact(value)` replaces the default rule: it removes every space and nothing else. Dots,
dashes and slashes stay (and then fail step 1), and letters are not re-cased, so lower case is
reported as `Characters`.

```text
function compact(value):
    return value with every " " removed
```

## Notes

- `ODD` by character (a digit and the letter with the same value share an entry):

  | Characters | Value | ODD |
  |---|---|---|
  | `0`, `A` | 0 | 1 |
  | `1`, `B` | 1 | 0 |
  | `2`, `C` | 2 | 5 |
  | `3`, `D` | 3 | 7 |
  | `4`, `E` | 4 | 9 |
  | `5`, `F` | 5 | 13 |
  | `6`, `G` | 6 | 15 |
  | `7`, `H` | 7 | 17 |
  | `8`, `I` | 8 | 19 |
  | `9`, `J` | 9 | 21 |
  | `K` | 10 | 2 |
  | `L` | 11 | 4 |
  | `M` | 12 | 18 |
  | `N` | 13 | 20 |
  | `O` | 14 | 11 |
  | `P` | 15 | 3 |
  | `Q` | 16 | 6 |
  | `R` | 17 | 8 |
  | `S` | 18 | 12 |
  | `T` | 19 | 14 |
  | `U` | 20 | 16 |
  | `V` | 21 | 10 |
  | `W` | 22 | 22 |
  | `X` | 23 | 25 |
  | `Y` | 24 | 24 |
  | `Z` | 25 | 23 |

- Month letters: `A` January, `B` February, `C` March, `D` April, `E` May, `H` June, `L` July,
  `M` August, `P` September, `R` October, `S` November, `T` December.
- Omocodia letters: `L`=0, `M`=1, `N`=2, `P`=3, `Q`=4, `R`=5, `S`=6, `T`=7, `U`=8, `V`=9. They are
  decoded only for the day; the year positions `s[6..8]` and the place-code digits are only
  shape-checked, and the checksum uses the letters as written.
- Day 00 and 40 are `Date`; 41-71 are women's days 1-31; 72 and above stay above 31 and are
  `Date`.
