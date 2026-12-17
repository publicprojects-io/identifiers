## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

This identifier is checked for format only: there is no published check digit, so no checksum
is applied.

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 6, 7, 8, 9 or 10, else report `Length`. This is
   `check_digits(s, [6, 7, 8, 9, 10])`.
2. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [6, 7, 8, 9, 10])                         # Characters, Length
    accept
```

## Notes

- Format only. The cédula has no check digit.
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string. Any
  string of only ASCII digits with an allowed length is accepted.
