## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [12])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 12, else report
   `Length`.
2. **Century digit.** Let `d = digits_of(s)`. The first digit `d[0]` must be 2 or 3, else report
   `Structure`.
3. **Birth date.** `century = 1700 + d[0] * 100` (2 gives 1900, 3 gives 2000).
   `is_calendar_date(century + field(s[1..3]), field(s[3..5]), field(s[5..7]))` must hold (year
   at positions 1-2, month 3-4, day 5-6; leap years exact), else report `Date`.
4. **Check digit.** `check = 11 - (weighted_sum(d, [2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]) mod 11)`
   (the first eleven digits), a value from 1 to 11. If `check` is 10 or 11, or it differs from
   `d[11]`, report `Checksum`.
5. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [12])                      # Characters, Length
    d = digits_of(s)
    if d[0] < 2 or d[0] > 3:
        report Structure                       # Structure
    century = 1700 + d[0] * 100
    if not is_calendar_date(century + field(s[1..3]), field(s[3..5]), field(s[5..7])):
        report Date                            # Date
    check = 11 - (weighted_sum(d, [2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]) mod 11)
    if check >= 10 or check != d[11]:
        report Checksum                        # Checksum
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`; so is the empty string.
- The century digit is checked before the date, and the date before the check digit, so
  `000000000027` is `Structure` and `290013501239` (month 13) is `Date`.
- A check of 10 (remainder 1) or 11 (remainder 0) does not fit one digit and is never issued,
  so such a value is always `Checksum`.
- The weights are not published by the Public Authority for Civil Information; they are the
  ones community validators agree on.
- Worked example: `290011501247`: century 1900, date 1990-01-15. 2·2 + 9·1 + 0·6 + 0·3 + 1·7 +
  1·9 + 5·10 + 0·5 + 1·8 + 2·4 + 4·2 = 103; 103 mod 11 = 4; 11 - 4 = 7, matching the twelfth
  digit.
