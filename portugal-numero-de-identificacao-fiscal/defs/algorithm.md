## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 9, else report `Length`. This is `check_digits(s, [9])`.
2. **Check digit.** `d = digits_of(s)`.
   `check = 11 - weighted_sum(d, [9, 8, 7, 6, 5, 4, 3, 2]) mod 11` (1 to 11); a check of 10
   or 11 is written as 0. It must equal `d[8]`, else report `Checksum`.
3. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [9])                                       # Characters, Length
    d = digits_of(s)
    check = 11 - weighted_sum(d, [9, 8, 7, 6, 5, 4, 3, 2]) mod 11
    if check >= 10: check = 0
    if check != d[8]:
        report Checksum                                        # Checksum
    accept
```

## Notes

- The first digit is not restricted (no category check).
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
