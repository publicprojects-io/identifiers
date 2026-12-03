## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [16])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 16, else report
   `Length`.
2. **Province.** If `s` starts with `00` (no province is numbered 00), report `Structure`. The
   rest of the region code (positions 2-5) is not checked.
3. **Birth date.** Let `day = field(s[6..8])`; if `day` is greater than 40 (a woman's day has 40
   added), subtract 40. `is_month_day(field(s[8..10]), day)` must hold (month at positions 8-9;
   the year at 10-11 has no century, so 29 February is accepted in any year), else report
   `Date`. The sequence (positions 12-15) is not checked.
4. Accept. There is no check digit.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [16])                      # Characters, Length
    if s[0..2] == "00":
        report Structure                       # Structure
    day = field(s[6..8])
    if day > 40:
        day = day - 40
    if not is_month_day(field(s[8..10]), day):
        report Date                            # Date
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`.
- Day field 00 and 40 are `Date` (40 is not reduced, since only values above 40 are); 41 to 71
  are days 1 to 31 for women; 72 to 99 reduce to 32 to 59 and are `Date`. Day 32 to 39 is
  `Date`.
- Worked example: `3171 0145 0180 0001` compacts to `3171014501800001`: province 31; day field
  45 becomes 5; month 01; accepted.
