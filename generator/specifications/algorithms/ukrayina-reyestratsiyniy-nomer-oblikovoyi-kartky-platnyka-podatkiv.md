## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [10])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 10, else report
   `Length`. The birth date encoded in the first five digits is not checked.
2. **Check digit.** Let `d = digits_of(s)`. Compute the signed sum of the first nine digits
   times the weights -1 5 7 9 4 6 10 5 7 (the first weight is negative, so the sum can be
   negative). Take `sum mod 11` as the non-negative remainder (0 to 10), then `mod 10` (so 10
   becomes 0). The result must equal `d[9]`, else report `Checksum`.
3. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [10])                      # Characters, Length
    d = digits_of(s)
    weights = [-1, 5, 7, 9, 4, 6, 10, 5, 7]
    sum = 0                                    # signed integer
    for i from 0 to 8:
        sum = sum + d[i] * weights[i]
    if (sum mod 11) mod 10 != d[9]:            # mod is the non-negative remainder
        report Checksum                        # Checksum
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`.
- The sum is negative only when the first digit outweighs the rest (for example `9000000000`:
  sum -9, -9 mod 11 = 2, so the check digit must be 2). Use a non-negative remainder (Euclidean
  modulo), not a truncating `%`.
- Worked example: `3006321856`: -3 + 0 + 0 + 54 + 12 + 12 + 10 + 40 + 35 = 160; 160 mod 11 = 6;
  6 mod 10 = 6, matching the tenth digit.
