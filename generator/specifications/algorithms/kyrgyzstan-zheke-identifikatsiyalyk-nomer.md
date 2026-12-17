## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

The check digit (the last digit) has no published algorithm, so no checksum is applied.

1. **Characters and length.** `check_digits(s, [14])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 14, else report
   `Length`.
2. **Sex digit.** `s[0]` must be `1` (female) or `2` (male), else report `Structure`.
3. **Birth date.** `is_calendar_date(field(s[5..9]), field(s[3..5]), field(s[1..3]))` must hold
   (DDMMYYYY at positions 1-8: day 1-2, month 3-4, four-digit year 5-8; leap years exact), else
   report `Date`.
4. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [14])                      # Characters, Length
    if s[0] not in {"1", "2"}:
        report Structure                       # Structure
    if not is_calendar_date(field(s[5..9]), field(s[3..5]), field(s[1..3])):
        report Date                            # Date
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`; so is the empty string.
- A legal entity's number begins with `0`; it is `Structure` here, because this is a personal
  identifier. The sex digit is checked before the date.
- Positions 9-13 (registration sign, three-digit serial, check digit) are not checked.
