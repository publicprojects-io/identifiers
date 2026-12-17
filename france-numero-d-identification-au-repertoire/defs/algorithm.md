## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters.** `s` must be non-empty and every character must be an ASCII digit or the
   upper-case letter `A` or `B`, else report `Characters` (lower case `a`/`b`, any other letter
   and any non-ASCII character are `Characters`).
2. **Length.** `len(s)` must be 15, else report `Length`. After step 1 `s` is ASCII, so this
   counts characters.
3. **Structure.** `s[0..5]` must be all digits; the department `s[5..7]` must be two digits or
   exactly `2A` or `2B`; `s[7..15]` must be all digits (`is_digits`). Otherwise (a letter
   anywhere but position 6, or `A`/`B` after a digit other than `2`) report `Structure`.
4. **Key.** Take the body `s[0..13]` and replace every `2A` with `19`, then every `2B` with `18`
   (left-to-right, non-overlapping; after step 3 only the department can match). The key
   `number(s[13..15])` must equal `97 - modulo(body, 97)`, else report `Checksum`.
5. Accept.

## Pseudocode

```text
function validate_compact(s):
    if s == "" or some character of s is not in "0123456789AB":
        report Characters                                      # Characters
    if len(s) != 15:
        report Length                                          # Length
    department = s[5..7]
    if not is_digits(s[..5])
       or not (is_digits(department) or department == "2A" or department == "2B")
       or not is_digits(s[7..]):
        report Structure                                       # Structure
    body = replace_all(replace_all(s[..13], "2A", "19"), "2B", "18")
    if 97 - modulo(body, 97) != number(s[13..]):
        report Checksum                                        # Checksum
    accept
```

## Notes

- Layout: `s[0]` sex, `s[1..3]` birth year, `s[3..5]` birth month, `s[5..7]` department,
  `s[7..10]` commune, `s[10..13]` order number, `s[13..15]` key. None of the date fields is
  checked; there is no `Date` rule.
- The key is always 1 to 97, so a key of `00` or `98`/`99` is always `Checksum`.
- Corsica: 2A is read as 19 and 2B as 18 for the key only.
  `replace_all(t, a, b)` replaces every non-overlapping occurrence of `a` in `t`, scanning left
  to right, with `b`.
