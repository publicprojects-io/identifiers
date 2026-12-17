## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

This identifier is checked for format only: the PhilSys Card Number encodes nothing about the
holder and no check digit is published, so no checksum is applied.

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 16, else report `Length`. This is
   `check_digits(s, [16])`.
2. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [16])                                     # Characters, Length
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`; so is the empty string. Any string of 16 ASCII digits is accepted.
- The written form `NNNN-NNNN-NNNN-NNNN` compacts to the sixteen digits. A twelve-digit value
  (such as the confidential PhilSys Number) is `Length`.
