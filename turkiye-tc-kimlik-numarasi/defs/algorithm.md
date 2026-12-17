## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 11, else report `Length`. This is `check_digits(s, [11])`.
2. **Leading digit.** `s[0]` must not be `0`, else report `Structure`.
3. **First check digit.** `d = digits_of(s)` (as signed integers).
   `odd = d[0] + d[2] + d[4] + d[6] + d[8]`, `even = d[1] + d[3] + d[5] + d[7]`.
   `(odd * 7 - even) mod 10` (non-negative remainder, the difference can be negative) must
   equal `d[9]`, else report `Checksum`.
4. **Second check digit.** `(d[0] + ... + d[9]) mod 10` must equal `d[10]`, else report
   `Checksum`.
5. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [11])                                      # Characters, Length
    if s[0] == "0":
        report Structure                                       # Structure
    d = digits_of(s)
    odd = d[0] + d[2] + d[4] + d[6] + d[8]
    even = d[1] + d[3] + d[5] + d[7]
    if (odd * 7 - even) mod 10 != d[9]:
        report Checksum                                        # Checksum
    if (d[0] + d[1] + ... + d[9]) mod 10 != d[10]:
        report Checksum                                        # Checksum
    accept
```

## Notes

- `mod` is the non-negative remainder: for example `-3 mod 10` is 7.
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
