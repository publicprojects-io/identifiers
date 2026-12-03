## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 9, else report `Length`. This is `check_digits(s, [9])`.
2. **11-proof.** `d = digits_of(s)` as signed integers.
   `sum = 9*d[0] + 8*d[1] + 7*d[2] + 6*d[3] + 5*d[4] + 4*d[5] + 3*d[6] + 2*d[7] - d[8]`.
   The sum must be divisible by 11 and not 0, else report `Checksum`.
3. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [9])                                       # Characters, Length
    d = digits_of(s)
    sum = 9*d[0] + 8*d[1] + 7*d[2] + 6*d[3] + 5*d[4] + 4*d[5] + 3*d[6] + 2*d[7] - 1*d[8]
    if sum mod 11 != 0 or sum == 0:
        report Checksum                                        # Checksum
    accept
```

## Notes

- The sum can be negative (for example `000000009` gives -9); only divisibility by 11 matters.
- `000000000` (sum 0) is `Checksum`; any other zero-sum value is too.
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
