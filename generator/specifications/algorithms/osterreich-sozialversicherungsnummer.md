## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 10, else report `Length`. This is `check_digits(s, [10])`.
2. **Serial.** `d = digits_of(s)`. `d[0]` must not be 0, else report `Structure`.
3. **Date.** Month `field(s[6..8])`, day `field(s[4..6])`; the year `s[8..10]` has no century.
   `is_month_day(month, day)` must hold (29 February always allowed), else report `Date`.
4. **Check digit.** `remainder = weighted_sum(d, [3, 7, 9, 0, 5, 8, 4, 2, 1, 6]) mod 11` (the
   check digit `d[3]` has weight 0). If the remainder is 10 (never issued) or differs from
   `d[3]`, report `Checksum`.
5. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [10])                                      # Characters, Length
    d = digits_of(s)
    if d[0] == 0:
        report Structure                                       # Structure
    if not is_month_day(field(s[6..8]), field(s[4..6])):
        report Date                                            # Date
    remainder = weighted_sum(d, [3, 7, 9, 0, 5, 8, 4, 2, 1, 6]) mod 11
    if remainder == 10 or remainder != d[3]:
        report Checksum                                        # Checksum
    accept
```

## Notes

- Layout: `s[0..3]` serial, `s[3]` check digit, `s[4..10]` date of birth DDMMYY.
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
