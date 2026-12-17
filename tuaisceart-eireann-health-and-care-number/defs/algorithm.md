## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 10, else report `Length`. This is `check_digits(s, [10])`.
2. **Digit values.** `d = digits_of(s)`: `d[0]` is the first digit, `d[9]` the check digit.
3. **Check digit.** Multiply `d[0]` to `d[8]` by the weights 10, 9, 8, 7, 6, 5, 4, 3, 2
   (`weighted_sum`) and take the sum modulo 11. The expected check is 0 when the remainder is
   0, otherwise 11 minus the remainder. If the expected check is 10 (never issued), or it
   differs from `d[9]`, report `Checksum`.
4. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [10])                                      # Characters, Length
    d = digits_of(s)
    remainder = weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) mod 11
    check = 0 if remainder == 0 else 11 - remainder
    if check == 10 or check != d[9]:
        report Checksum                                        # Checksum
    accept
```

## Notes

- Non-ASCII input fails step 1, so it is always reported as `Characters`; so is the empty
  string.
- The check digit itself (`d[9]`) carries no weight.
- A remainder of 1 gives a check of 10, which no digit can match; such numbers are never issued
  and are always `Checksum`.
