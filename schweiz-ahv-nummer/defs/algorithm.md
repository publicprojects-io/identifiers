## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 13, else report `Length`. This is `check_digits(s, [13])`.
2. **Prefix.** `s` must start with `756` (the ISO 3166 numeric code of Switzerland), else
   report `Structure`.
3. **EAN-13 check digit.** `d = digits_of(s)`. Sum `d[0]` to `d[11]`, each multiplied by 1 at
   an even index and 3 at an odd index. `(10 - sum mod 10) mod 10` must equal `d[12]`, else
   report `Checksum`.
4. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [13])                                      # Characters, Length
    if s[0..3] != "756":
        report Structure                                       # Structure
    d = digits_of(s)
    sum = 0
    for i in 0..12:
        sum = sum + d[i] * (1 if i mod 2 == 0 else 3)
    if (10 - sum mod 10) mod 10 != d[12]:
        report Checksum                                        # Checksum
    accept
```

## Notes

- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
- Weights from the left: 1 3 1 3 1 3 1 3 1 3 1 3 over the first twelve digits.
