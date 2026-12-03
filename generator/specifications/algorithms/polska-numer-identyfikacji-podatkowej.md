## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 10, else report `Length`. This is `check_digits(s, [10])`.
2. **Check digit.** `d = digits_of(s)`.
   `remainder = weighted_sum(d, [6, 5, 7, 2, 3, 4, 5, 6, 7]) mod 11` over `d[0]` to `d[8]`. If
   the remainder is 10 (never issued) or differs from `d[9]`, report `Checksum`.
3. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [10])                                      # Characters, Length
    d = digits_of(s)
    remainder = weighted_sum(d, [6, 5, 7, 2, 3, 4, 5, 6, 7]) mod 11
    if remainder == 10 or remainder != d[9]:
        report Checksum                                        # Checksum
    accept
```

## Notes

- Layout: `s[0..3]` tax office code, `s[3..9]` serial, `s[9]` check digit. The tax office code
  is not checked.
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
