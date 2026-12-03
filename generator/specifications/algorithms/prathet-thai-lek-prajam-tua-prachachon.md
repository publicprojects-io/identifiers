## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [13])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 13, else report
   `Length`.
2. **Check digit.** Let `d = digits_of(s)` and
   `sum = weighted_sum(d, [13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2])` (the first twelve digits).
   The check `(11 - sum mod 11) mod 10` (so 10 becomes 0 and 11 becomes 1) must equal `d[12]`,
   else report `Checksum`.
3. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [13])                      # Characters, Length
    d = digits_of(s)
    sum = weighted_sum(d, [13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2])
    if (11 - (sum mod 11)) mod 10 != d[12]:
        report Checksum                        # Checksum
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`.
- The first digit (person category) is not checked.
- Worked example: `1-1017-00203-51-4` compacts to `1101700203514`; the first twelve digits
  1 1 0 1 7 0 0 2 0 3 5 1 weighted 13 down to 2 sum to 139; 139 mod 11 = 7; (11 - 7) mod 10 = 4,
  matching the thirteenth digit.
