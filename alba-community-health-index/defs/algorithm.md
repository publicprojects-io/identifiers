## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 10, else report `Length`. This is `check_digits(s, [10])`.
2. **Date of birth.** The day is `field(s[0..2])` and the month `field(s[2..4])`; the year
   `s[4..6]` has no century and is not read. `is_month_day(month, day)` must hold (the pair
   exists in some year, so 29 February is always allowed), else report `Date`.
3. **Check digit.** `d = digits_of(s)`. Multiply `d[0]` to `d[8]` by 10, 9, 8, 7, 6, 5, 4, 3, 2
   (`weighted_sum`) and take the sum modulo 11. The expected check is 0 when the remainder is
   0, otherwise 11 minus the remainder. If it is 10, or it differs from `d[9]`, report
   `Checksum`.
4. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [10])                                      # Characters, Length
    if not is_month_day(field(s[2..4]), field(s[0..2])):
        report Date                                            # Date
    d = digits_of(s)
    remainder = weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) mod 11
    check = 0 if remainder == 0 else 11 - remainder
    if check == 10 or check != d[9]:
        report Checksum                                        # Checksum
    accept
```

## Notes

- Layout: `d[0..6]` DDMMYY, `d[6..8]` serial, `d[8]` sex (odd male, even female, not checked),
  `d[9]` check digit.
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
- The date rule runs before the checksum: `3201801238` (day 32) is `Date`, while
  `0101801239` (the example with its check digit changed) is `Checksum`.
- Same Modulus-11 scheme as the NHS number; a check of 10 is never issued.
