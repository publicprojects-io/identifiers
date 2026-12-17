## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

The check digit has no published algorithm, so no checksum is applied.

1. **Characters and length.** `check_digits(s, [12])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 12, else report
   `Length`.
2. **Sex digit.** `s[0]` must be `1` (male) or `2` (female), else report `Structure`.
3. **Year of birth.** `field(s[1..5])` must be 1900 to 2099 inclusive, else report `Structure`.
4. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [12])                      # Characters, Length
    if s[0] not in {"1", "2"}:
        report Structure                       # Structure
    if not (1900 <= field(s[1..5]) <= 2099):
        report Structure                       # Structure
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`; so is the empty string.
- The year is only range-checked; it is not compared with today's date, and no `Date` error is
  ever reported.
- Positions 5-10 are the serial and position 11 the unverified check digit.
