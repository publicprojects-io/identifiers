## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 11, else report `Length`. This is `check_digits(s, [11])`.
2. **New-style code.** If `s` starts with `32`, accept (no date, no check digit).
3. **Century digit.** `d = digits_of(s)`. `d[6]` must be 0, 1 or 2, else report `Structure`.
4. **Date.** `century = 1800 + d[6] * 100`.
   `is_calendar_date(century + field(s[4..6]), field(s[2..4]), field(s[0..2]))` (DDMMYY) must
   hold, else report `Date`.
5. **Check digit.** `sum = weighted_sum(d, [1, 6, 3, 7, 9, 10, 5, 8, 4, 2])` over `d[0]` to
   `d[9]`; `(1101 - sum) mod 11 mod 10` must equal `d[10]`, else report `Checksum`.
6. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [11])                                      # Characters, Length
    if s[0..2] == "32":
        accept
    d = digits_of(s)
    if d[6] > 2:
        report Structure                                       # Structure
    century = 1800 + d[6] * 100
    if not is_calendar_date(century + field(s[4..6]), field(s[2..4]), field(s[0..2])):
        report Date                                            # Date
    sum = weighted_sum(d, [1, 6, 3, 7, 9, 10, 5, 8, 4, 2])
    if (1101 - sum) mod 11 mod 10 != d[10]:
        report Checksum                                        # Checksum
    accept
```

## Notes

- Any eleven digits starting `32` are accepted, whatever follows.
- An old-style code starting with `32` cannot exist (day 32), so the prefix test is unambiguous.
- `1101 - sum` is always positive (the sum is at most 495); a remainder of 10 becomes 0.
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
