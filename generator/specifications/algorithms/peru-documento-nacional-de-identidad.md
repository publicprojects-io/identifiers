## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters.** `is_upper_alnum(s)` must hold (non-empty, only ASCII digits and upper-case
   letters), else report `Characters`.
2. **Length.** `len(s)` must be 8 or 9, else report `Length` (`s` is ASCII after step 1).
3. **Number.** `s[0..8]` must be all digits (`is_digits`), else report `Characters` (not
   `Structure`).
4. **No check character.** If `len(s)` is 8, accept.
5. **Check character.** `r = weighted_sum(digits_of(s[0..8]), [3, 2, 7, 6, 5, 4, 3, 2]) mod 11`.
   `s[8]` must equal the character at index `r` of `65432110987` or the character at index
   `r` of `KJIHGFEDCBA`, else report `Checksum`.
6. Accept.

## Pseudocode

```text
function validate_compact(s):
    if not is_upper_alnum(s):
        report Characters                                      # Characters
    if len(s) != 8 and len(s) != 9:
        report Length                                          # Length
    if not is_digits(s[..8]):
        report Characters                                      # Characters
    if len(s) == 8:
        accept
    r = weighted_sum(digits_of(s[..8]), [3, 2, 7, 6, 5, 4, 3, 2]) mod 11
    if s[8] != "65432110987"[r] and s[8] != "KJIHGFEDCBA"[r]:
        report Checksum                                        # Checksum
    accept
```

## Notes

- Check tables by `r`:

  | r | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
  |---|---|---|---|---|---|---|---|---|---|---|---|
  | digit | 6 | 5 | 4 | 3 | 2 | 1 | 1 | 0 | 9 | 8 | 7 |
  | letter | K | J | I | H | G | F | E | D | C | B | A |

- The digit and letter forms are equally accepted; the digit `1` is correct for both `r = 5`
  and `r = 6`.
- The length is checked before the number: an eight- or nine-character value with a letter in
  `s[0..8]` is `Characters`, a value of another length is `Length`.
- Examples: `10117410` and `10117410G` are valid (r = 4); `101174103` is `Checksum`.
