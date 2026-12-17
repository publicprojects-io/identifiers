## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

There is no check digit, so no checksum is applied.

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 13, else report `Length`. This is `check_digits(s, [13])`.
2. **Province.** `s[0]` must be `1` to `7`, else report `Structure`.
3. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [13])                                      # Characters, Length
    if not ("1" <= s[0] <= "7"):
        report Structure                                       # Structure
    accept
```

## Notes

- The final digit (odd male, even female) and the rest of the locality and family number are
  not checked.
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
