## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [12])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 12, else report
   `Length`.
2. **Birth date.** `is_month_day(field(s[2..4]), field(s[4..6]))` must hold (month at positions
   2-3, day at 4-5; the year at 0-1 has no century, so 29 February is accepted in any year), else
   report `Date`. The place-of-birth code (positions 6-7) and the serial (8-11) are not checked.
3. Accept. There is no check digit.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [12])                      # Characters, Length
    if not is_month_day(field(s[2..4]), field(s[4..6])):
        report Date                            # Date
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`.
- Worked example: `800101-14-5678` compacts to `800101145678`: month 01, day 01, so it is
  accepted.
