## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

This identifier is checked for format only: the check digit (position 2) has no published formula,
so no checksum is applied.

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 11, else report `Length`. This is
   `check_digits(s, [11])`.
2. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [11])                                     # Characters, Length
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`; so is the empty string. Any string of 11 ASCII digits is accepted.
- The number encodes no date of birth or sex.
