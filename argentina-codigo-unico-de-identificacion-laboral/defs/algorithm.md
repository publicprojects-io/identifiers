## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [11])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 11, else report
   `Length`.
2. **Type prefix.** The first two characters `s[0..2]` must be one of `20`, `23`, `24`, `27`,
   `30`, `33`, `34`, else report `Structure`.
3. **Check digit.** Let `d = digits_of(s)`. Let `n = 11 - weighted_sum(d, [5, 4, 3, 2, 7, 6, 5,
   4, 3, 2]) mod 11` (the ten weights cover `d[0]` to `d[9]` only), a value from 1 to 11; a value
   of 11 becomes 0. If the check is 10 (no valid number exists for this prefix and DNI), or it
   differs from `d[10]`, report `Checksum`.
4. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [11])                      # Characters, Length
    if s[0..2] not in ["20", "23", "24", "27", "30", "33", "34"]:
        report Structure                       # Structure
    d = digits_of(s)
    check = 11 - (weighted_sum(d, [5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) mod 11)
    if check == 11:
        check = 0
    if check == 10 or check != d[10]:
        report Checksum                        # Checksum
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`.
- A check of 10 is always `Checksum`, whatever the eleventh digit (AFIP issues such people a
  different prefix, 23 or 33, instead).
- Worked example: `20-12345678-6` compacts to `20123456786`; 2·5 + 0·4 + 1·3 + 2·2 + 3·7 + 4·6 +
  5·5 + 6·4 + 7·3 + 8·2 = 148; 148 mod 11 = 5; 11 - 5 = 6, matching the last digit.
