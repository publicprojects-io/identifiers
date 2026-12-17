## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

No check algorithm is published, so no checksum is applied; the shape is checked.

1. **Characters.** `is_upper_alnum(s)` must hold (non-empty, only ASCII digits and upper-case
   letters), else report `Characters`.
2. **Length.** `len(s)` must be 14, else report `Length` (`s` is ASCII after step 1).
3. **Layout.** `s[0..2]` must be letters (`is_upper`) and `s[2..10]` digits (`is_digits`),
   else report `Structure`. `s[10..14]` may be any digits or upper-case letters.
4. Accept.

## Pseudocode

```text
function validate_compact(s):
    if not is_upper_alnum(s):
        report Characters                                      # Characters
    if len(s) != 14:
        report Length                                          # Length
    if not (is_upper(s[0..2]) and is_digits(s[2..10])):
        report Structure                                       # Structure
    accept
```

## Notes

- Non-ASCII input and lower-case letters fail step 1, so they are always reported as
  `Characters`; so is the empty string. Length is measured after that check, when `s` is ASCII.
- Any two letters are accepted as the prefix, not only `CM` and `CF`.
