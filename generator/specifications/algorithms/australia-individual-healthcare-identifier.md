## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [16])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 16, else report
   `Length`.
2. **Prefix.** `s` must start with `800360` (80036 the Australian healthcare issuer prefix, then
   0 for an individual), else report `Structure`. Provider (`800361`) and organisation
   (`800362`) identifiers are therefore `Structure`.
3. **Luhn check.** `luhn_valid(s)` over all sixteen digits must hold, else report `Checksum`.
4. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [16])                      # Characters, Length
    if s[0..6] != "800360":
        report Structure                       # Structure
    if not luhn_valid(s):
        report Checksum                        # Checksum
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`.
