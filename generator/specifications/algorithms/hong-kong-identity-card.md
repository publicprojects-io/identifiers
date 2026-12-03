## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).
For this number that is the value with separators and every bracket removed (see Custom
normalization below).

1. **Characters.** `is_upper_alnum(s)`: `s` must be non-empty and contain only ASCII digits and
   upper-case letters, else report `Characters`. Lower-case letters are `Characters`.
2. **Layout and length.** Let `letters` be the number of upper-case letters at the start of `s`
   (the run stops at the first digit; it may be 0 or more than 2). The layout is right when all
   of these hold, checked in this order and stopping at the first that fails:
   - `letters` is 1 or 2;
   - `len(s) == letters + 7`;
   - `is_digits(s[letters..letters + 6])` (six digits after the letters);
   - the last character `s[len(s) - 1]` is an ASCII digit or `A`.

   If the layout is wrong: when `len(s)` is 8 or 9, report `Structure`; at any other length,
   report `Length`. After step 1 `s` is all ASCII, so length is in characters.
3. **Check character.** Letter values are `A` = 10 to `Z` = 35 (code - code of `A` + 10). Build
   eight values: first slot 36 when `letters` is 1, else the value of `s[0]`; second slot the
   value of `s[letters - 1]` (the last leading letter); then `digits_of(s[letters..letters + 6])`.
   Let `sum = weighted_sum(values, [9, 8, 7, 6, 5, 4, 3, 2])` and `n = 11 - sum mod 11` (1 to 11).
   The expected character is `0` when `n` is 11, `A` when `n` is 10, and the digit `n` otherwise.
   It must equal the last character of `s`, else report `Checksum`.
4. Accept.

## Pseudocode

```text
function letter(c):
    return (c - 'A') + 10

function validate_compact(s):
    if not is_upper_alnum(s):
        report Characters                      # Characters
    letters = number of leading characters of s in 'A'..'Z'
    last = s[len(s) - 1]
    shape = (letters == 1 or letters == 2)
            and len(s) == letters + 7
            and is_digits(s[letters..letters + 6])
            and (last is an ASCII digit or last == 'A')
    if not shape:
        if len(s) == 8 or len(s) == 9:
            report Structure                   # Structure
        report Length                          # Length
    first = 36 if letters == 1 else letter(s[0])
    values = [first, letter(s[letters - 1])] + digits_of(s[letters..letters + 6])
    sum = weighted_sum(values, [9, 8, 7, 6, 5, 4, 3, 2])
    n = 11 - (sum mod 11)
    if n == 11: expected = '0'
    else if n == 10: expected = 'A'
    else: expected = the digit character for n
    if expected != last:
        report Checksum                        # Checksum
    accept
```

## Custom normalization

`compact(value)` first applies `strip_separators(value)` (removes every space, `.`, `-` and `/`),
then removes every `(` and `)` wherever they occur. Nothing else is changed (no case folding),
so `A123456(3)` becomes `A1234563`.

```text
function compact(value):
    t = strip_separators(value)
    return t with every '(' and ')' removed
```

## Notes

- Non-ASCII input: a non-ASCII character fails `is_upper_alnum`, so it is always reported as
  `Characters`, whatever the length.
- `Structure` versus `Length` depends only on the total length: any wrong layout at 8 or 9
  characters is `Structure` (for example `12345678` with no leading letter, `ABC123456` with
  three, `A12345B7` with a letter among the digits, or `A123456B` with a check letter other than
  `A`), and at any other length it is `Length`, even if the letter count is the cause (for
  example `ABC1234567`, 10 characters).
- A check character `A` cannot be confused with a leading letter: the leading-letter run stops at
  the first digit.
- Worked example: `A123456(3)` compacts to `A1234563`: values 36 10 1 2 3 4 5 6 weighted 9 down
  to 2 give 324 + 80 + 7 + 12 + 15 + 16 + 15 + 12 = 481; 481 mod 11 = 8; 11 - 8 = 3, matching
  the last character.
