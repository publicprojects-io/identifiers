## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 9, else report `Length`. This is `check_digits(s, [9])`.
2. **Check digit.** `d = digits_of(s)`. `weighted_sum(d, [3, 7, 3, 7, 3, 7, 3, 7]) mod 10`
   over `d[0]` to `d[7]` must equal `d[8]`, else report `Checksum`.
3. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [9])                                       # Characters, Length
    d = digits_of(s)
    if weighted_sum(d, [3, 7, 3, 7, 3, 7, 3, 7]) mod 10 != d[8]:
        report Checksum                                        # Checksum
    accept
```

## Notes

- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
