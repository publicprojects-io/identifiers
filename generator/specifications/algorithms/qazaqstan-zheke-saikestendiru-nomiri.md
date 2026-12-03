## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [12])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 12, else report
   `Length`.
2. **Century-and-sex digit.** Let `d = digits_of(s)`. The seventh digit `d[6]` must be 1 to 6,
   else report `Structure`.
3. **Birth date.** `century = 1800 + ((d[6] - 1) div 2) * 100` (1-2 give 1800, 3-4 give 1900,
   5-6 give 2000). `is_calendar_date(century + field(s[0..2]), field(s[2..4]), field(s[4..6]))`
   must hold (year at positions 0-1, month 2-3, day 4-5; leap years exact), else report `Date`.
4. **Check digit.** `check = weighted_sum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]) mod 11` (the
   first eleven digits). If `check` is 10, recompute
   `check = weighted_sum(d, [3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2]) mod 11`. If `check` is still 10,
   or it differs from `d[11]`, report `Checksum`.
5. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [12])                      # Characters, Length
    d = digits_of(s)
    if d[6] < 1 or d[6] > 6:
        report Structure                       # Structure
    century = 1800 + ((d[6] - 1) div 2) * 100
    if not is_calendar_date(century + field(s[0..2]), field(s[2..4]), field(s[4..6])):
        report Date                            # Date
    check = weighted_sum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]) mod 11
    if check == 10:
        check = weighted_sum(d, [3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2]) mod 11
    if check == 10 or check != d[11]:
        report Checksum                        # Checksum
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`.
- The century digit is checked before the date, so `0`, `7`, `8` or `9` at position 6 is
  `Structure` even when the date is also impossible.
- Worked example: `950101300016`: digit 3 gives 1900, date 1995-01-01. First pass: 9·1 + 5·2 +
  0·3 + 1·4 + 0·5 + 1·6 + 3·7 + 0·8 + 0·9 + 0·10 + 1·11 = 61; 61 mod 11 = 6, matching the
  twelfth digit.
