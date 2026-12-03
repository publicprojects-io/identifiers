## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [9])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 9, else report
   `Length`. A shorter number is not left-padded with zeros, so it is `Length`.
2. **Check.** Let `d = digits_of(s)`. For each digit `d[i]` (`i` from 0 to 8), multiply by 1
   when `i` is even and by 2 when `i` is odd; if the product exceeds 9, subtract 9. The total of
   the nine results must be a multiple of 10, else report `Checksum`.
3. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [9])                       # Characters, Length
    d = digits_of(s)
    total = 0
    for i from 0 to 8:
        product = d[i] * (1 if i mod 2 == 0 else 2)
        if product > 9:
            product = product - 9
        total = total + product
    if total mod 10 != 0:
        report Checksum                        # Checksum
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`.
- `000000000` passes (total 0). Worked example: `000000018`: products 0 … 0, 1·2 = 2, 8·1 = 8;
  total 10, so it is accepted.
