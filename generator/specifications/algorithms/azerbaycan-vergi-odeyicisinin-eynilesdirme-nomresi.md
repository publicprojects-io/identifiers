## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [10])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 10, else report
   `Length`.
2. **Taxpayer type.** The last character `s[9]` must be `1` (legal person) or `2` (natural
   person), else report `Structure`.
3. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [10])                      # Characters, Length
    if s[9] not in {"1", "2"}:
        report Structure                       # Structure
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`; so is the empty string.
- Layout: two digits for the territorial unit, a six-digit serial, a check digit (position 8)
  whose algorithm is not published and is therefore not verified, and the taxpayer-type digit.
