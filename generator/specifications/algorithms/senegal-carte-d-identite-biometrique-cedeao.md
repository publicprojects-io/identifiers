## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

The check digit (the last digit) has no published algorithm, so no checksum is applied.

1. **Characters and length.** `check_digits(s, [17])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 17, else report
   `Length`.
2. **Sex digit.** `s[0]` must be `1` (male) or `2` (female), else report `Structure`.
3. **Birth date.** `is_calendar_date(field(s[3..7]), field(s[7..9]), field(s[9..11]))` must hold
   (YYYYMMDD at positions 3-10; leap years exact), else report `Date`.
4. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [17])                      # Characters, Length
    if s[0] not in {"1", "2"}:
        report Structure                       # Structure
    if not is_calendar_date(field(s[3..7]), field(s[7..9]), field(s[9..11])):
        report Date                            # Date
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`; so is the empty string.
- The region code (positions 1-2), the serial (11-15) and the check digit (16) are not checked.
- The written form `1 01 19800115 12345 6` compacts to seventeen digits by removing the spaces.
