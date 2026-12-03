## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

This identifier is checked for format only: each regional health service has its own layout
and no common check is published, so no checksum is applied.

1. **Characters.** `is_upper_alnum(s)` must hold (non-empty, only ASCII digits and upper-case
   letters), else report `Characters`.
2. **Length.** `len(s)` must be 8 to 16, else report `Length` (`s` is ASCII after step 1).
3. Accept.

## Pseudocode

```text
function validate_compact(s):
    if not is_upper_alnum(s):
        report Characters                                      # Characters
    if not (8 <= len(s) <= 16):
        report Length                                          # Length
    accept
```

## Notes

- Format only: any mix of digits and upper-case letters in any order, 8 to 16 long, is
  accepted. The national CIP-SNS code is 16 characters; regional codes are shorter.
- Lower-case letters and non-ASCII characters are `Characters`.
