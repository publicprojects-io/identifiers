## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters.** `is_upper_alnum(s)`: `s` must be non-empty and contain only ASCII digits and
   upper-case letters, else report `Characters`. Lower-case letters are `Characters`.
2. **Length.** `len(s)` must be 10, else report `Length`. After step 1 `s` is all ASCII.
3. **Layout.** `s[0]` must be an upper-case letter, `s[1]` must be `1`, `2`, `8` or `9`, and
   `is_digits(s[1..])` (positions 1 to 9 all digits) must hold; otherwise report `Structure`.
4. **Check.** Let `code` be the index of `s[0]` in `ABCDEFGHJKLMNPQRSTUVXYWZIO` plus 10 (table
   below) and `d = digits_of(s[1..])` (nine digits). The sum
   `code div 10 + (code mod 10) * 9 + weighted_sum(d, [8, 7, 6, 5, 4, 3, 2, 1]) + d[8]` must be
   a multiple of 10, else report `Checksum`. (`weighted_sum` covers `d[0]` to `d[7]`; the check
   digit `d[8]` has weight 1.)
5. Accept.

### Letter codes

| Letter | A | B | C | D | E | F | G | H | J | K | L | M | N |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Code | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 | 20 | 21 | 22 |

| Letter | P | Q | R | S | T | U | V | X | Y | W | Z | I | O |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Code | 23 | 24 | 25 | 26 | 27 | 28 | 29 | 30 | 31 | 32 | 33 | 34 | 35 |

## Pseudocode

```text
function validate_compact(s):
    if not is_upper_alnum(s):
        report Characters                      # Characters
    if len(s) != 10:
        report Length                          # Length
    if not ('A' <= s[0] <= 'Z') or s[1] not in {'1', '2', '8', '9'} or not is_digits(s[1..]):
        report Structure                       # Structure
    code = (index of s[0] in "ABCDEFGHJKLMNPQRSTUVXYWZIO") + 10
    d = digits_of(s[1..])
    sum = code div 10 + (code mod 10) * 9 + weighted_sum(d, [8, 7, 6, 5, 4, 3, 2, 1]) + d[8]
    if sum mod 10 != 0:
        report Checksum                        # Checksum
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character fails `is_upper_alnum`, so it is always reported as
  `Characters`, whatever the length.
- All 26 letters appear in the code order, so every first letter has a code.
- Worked example: `A123456789`: code 10 gives 1 + 0·9 = 1; 1·8 + 2·7 + 3·6 + 4·5 + 5·4 + 6·3 +
  7·2 + 8·1 = 130; plus the check digit 9: 1 + 130 + 9 = 140, a multiple of 10, so it is
  accepted.
