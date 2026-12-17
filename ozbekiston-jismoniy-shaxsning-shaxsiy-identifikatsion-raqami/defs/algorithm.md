## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

The check-digit formula is not published, so no checksum is applied; only the digits, the
length and the first digit's range are checked.

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 14, else report `Length`. This is `check_digits(s, [14])`.
2. **Sex and century.** `s[0]` must be `1` to `6`, else report `Structure`.
3. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [14])                                      # Characters, Length
    if not ("1" <= s[0] <= "6"):
        report Structure                                       # Structure
    accept
```

## Notes

- The date of birth in the following digits is not checked (no `Date` rule), nor the district,
  sequence or check digit.
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
