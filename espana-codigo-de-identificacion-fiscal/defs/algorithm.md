## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters.** `is_upper_alnum(s)` must hold (non-empty, only ASCII digits and upper-case
   letters), else report `Characters`.
2. **Length.** `len(s)` must be 9, else report `Length` (`s` is ASCII after step 1).
3. **Structure.** `s[0..8]` must be digits (`is_digits`) and `s[8]` an upper-case letter, else
   report `Structure`.
4. **Control letter.** The character at index `number(s[0..8]) mod 23` of
   `TRWAGMYFPDXBNJZSQVHLCKE` must equal `s[8]`, else report `Checksum`.
5. Accept.

## Pseudocode

```text
function validate_compact(s):
    if not is_upper_alnum(s):
        report Characters                                      # Characters
    if len(s) != 9:
        report Length                                          # Length
    if not is_digits(s[..8]) or s[8] not in "A".."Z":
        report Structure                                       # Structure
    table = "TRWAGMYFPDXBNJZSQVHLCKE"
    if table[number(s[..8]) mod 23] != s[8]:
        report Checksum                                        # Checksum
    accept
```

## Notes

- Control letters by remainder: 0 `T`, 1 `R`, 2 `W`, 3 `A`, 4 `G`, 5 `M`, 6 `Y`, 7 `F`, 8 `P`,
  9 `D`, 10 `X`, 11 `B`, 12 `N`, 13 `J`, 14 `Z`, 15 `S`, 16 `Q`, 17 `V`, 18 `H`, 19 `L`, 20 `C`,
  21 `K`, 22 `E`.
- A NIE (leading `X`, `Y` or `Z`) or a CIF is `Structure`; lower-case letters and non-ASCII
  characters (including `Ñ`) are `Characters`.
