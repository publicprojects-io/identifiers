## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

No check digit is published, so no checksum is applied.

1. **Characters and length.** `check_digits(s, [11])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 11, else report
   `Length`.
2. **Century digit.** `s[0]` must be `2` (1900s) or `3` (2000s), else report `Structure`.
3. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [11])                      # Characters, Length
    if s[0] not in {"2", "3"}:
        report Structure                       # Structure
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`; so is the empty string.
- The two year digits (positions 1-2), the nationality code (3-5) and the serial (6-10) are not
  checked.
