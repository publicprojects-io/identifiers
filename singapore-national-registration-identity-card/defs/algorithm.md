## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters.** `is_upper_alnum(s)`: `s` must be non-empty and contain only ASCII digits and
   upper-case letters, else report `Characters`. Lower-case letters are `Characters`.
2. **Length.** `len(s)` must be 9, else report `Length`. After step 1 `s` is all ASCII.
3. **Layout.** `s[0]` must be `S`, `T`, `F` or `G`; `is_digits(s[1..8])` (positions 1 to 7 are
   digits); and `s[8]` must be an upper-case letter. Otherwise report `Structure`.
4. **Check letter.** `offset` is 4 when `s[0]` is `T` or `G`, else 0. Let
   `sum = weighted_sum(digits_of(s[1..8]), [2, 7, 6, 5, 4, 3, 2]) + offset`. Look up
   `sum mod 11` (0 to 10) in the table `JZIHGFEDCBA` when `s[0]` is `S` or `T`, and in
   `XWUTRQPNMLK` when it is `F` or `G`. The letter found must equal `s[8]`, else report
   `Checksum`.
5. Accept.

### Check-letter tables

| `sum mod 11` | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `S`, `T` | J | Z | I | H | G | F | E | D | C | B | A |
| `F`, `G` | X | W | U | T | R | Q | P | N | M | L | K |

## Pseudocode

```text
function validate_compact(s):
    if not is_upper_alnum(s):
        report Characters                      # Characters
    if len(s) != 9:
        report Length                          # Length
    if s[0] not in {'S', 'T', 'F', 'G'} or not is_digits(s[1..8]) or not ('A' <= s[8] <= 'Z'):
        report Structure                       # Structure
    offset = 4 if s[0] in {'T', 'G'} else 0
    sum = weighted_sum(digits_of(s[1..8]), [2, 7, 6, 5, 4, 3, 2]) + offset
    table = "JZIHGFEDCBA" if s[0] in {'S', 'T'} else "XWUTRQPNMLK"
    if table[sum mod 11] != s[8]:
        report Checksum                        # Checksum
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character fails `is_upper_alnum`, so it is always reported as
  `Characters`, whatever the length.
- Other prefix letters (for example `M`) are `Structure`, not `Characters`.
- Worked example: `S1234567D`: 1·2 + 2·7 + 3·6 + 4·5 + 5·4 + 6·3 + 7·2 = 106, offset 0;
  106 mod 11 = 7, and `JZIHGFEDCBA`[7] is `D`, so it is accepted.
