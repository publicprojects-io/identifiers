## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

This identifier is checked for format only: no check-digit algorithm is published, so no
checksum is applied.

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 14, else report `Length`. This is
   `check_digits(s, [14])`.
2. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [14])                                     # Characters, Length
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`; so is the empty string. Any string of 14 ASCII digits is accepted.
- The usual written form `NN-NNNN-NNNN-NNNN` compacts to the fourteen digits by removing the
  dashes. An ABHA address (`name@abdm`) is not this identifier: `@` is `Characters`.
