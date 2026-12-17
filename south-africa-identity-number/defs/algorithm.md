## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [13])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 13, else report
   `Length`.
2. **Birth date.** `is_month_day(field(s[2..4]), field(s[4..6]))` must hold (month at positions
   2-3, day at 4-5; the year at 0-1 is not used because the century is not encoded, so
   29 February is accepted in any year), else report `Date`.
3. **Citizenship digit.** `s[10]` (the eleventh digit) must be `0` or `1`, else report
   `Structure`. The sequence digits 6-9 and the twelfth digit are not checked.
4. **Luhn check.** `luhn_valid(s)` over all thirteen digits must hold, else report `Checksum`.
5. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [13])                      # Characters, Length
    if not is_month_day(field(s[2..4]), field(s[4..6])):
        report Date                            # Date
    if s[10] != '0' and s[10] != '1':
        report Structure                       # Structure
    if not luhn_valid(s):
        report Checksum                        # Checksum
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`.
- The date is checked before the citizenship digit, so a number with both an impossible date
  and a bad eleventh digit is `Date`.
