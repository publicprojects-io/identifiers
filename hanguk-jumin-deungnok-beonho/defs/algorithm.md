## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

No check digit is applied: numbers issued since October 2020 no longer satisfy the old check,
so only the date of birth is checked.

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 13, else report `Length`. This is `check_digits(s, [13])`.
2. **Century.** From the sex-and-century digit `s[6]`: `9` or `0` gives 1800; `1`, `2`, `5` or
   `6` gives 1900; any other digit (`3`, `4`, `7`, `8`) gives 2000.
3. **Date.** `is_calendar_date(century + field(s[0..2]), field(s[2..4]), field(s[4..6]))`
   (YYMMDD) must hold, else report `Date`.
4. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [13])                                      # Characters, Length
    if s[6] in "90": century = 1800
    else if s[6] in "1256": century = 1900
    else: century = 2000
    if not is_calendar_date(century + field(s[0..2]), field(s[2..4]), field(s[4..6])):
        report Date                                            # Date
    accept
```

## Notes

- `s[7..13]` are not checked at all, and every value of `s[6]` names a century, so there is
  no `Structure` rule.
- Leap years follow the century: `0002293000000` (2000) is valid, `0002291000000` (1900) is
  `Date`.
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
