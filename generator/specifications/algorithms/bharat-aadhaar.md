## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [12])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 12, else report
   `Length`.
2. **First digit.** If the first character `s[0]` is `0` or `1`, report `Structure` (UIDAI only
   issues numbers starting 2 to 9). This fires before the checksum is computed.
3. **Verhoeff check.** The whole twelve-digit string, the last digit being the check digit, must
   pass `verhoeff_valid(s)`, else report `Checksum`.
4. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [12])                      # Characters, Length
    if s[0] == '0' or s[0] == '1':
        report Structure                       # Structure
    if not verhoeff_valid(s):
        report Checksum                        # Checksum
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`.
- Examples from the tests: `1341 2341 2346` is `Structure` (leading 1, checked before the
  Verhoeff check); `2341 2341 2345` is `Checksum`; `2341 2341 2346` is valid.
