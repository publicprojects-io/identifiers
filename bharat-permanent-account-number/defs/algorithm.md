## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

The check letter's algorithm is not published, so no checksum is applied.

1. **Characters.** `is_upper_alnum(s)` must hold (non-empty, only ASCII digits and upper-case
   letters), else report `Characters`.
2. **Length.** `len(s)` must be 10, else report `Length` (`s` is ASCII after step 1).
3. **Layout.** `s[0..5]` must be letters (`is_upper`), `s[5..9]` digits (`is_digits`) and
   `s[9..10]` a letter (`is_upper`), else report `Structure`.
4. **Status and serial.** The holder-status letter `s[3]` must be one of
   `A B C F G H J L P T`, and the serial `field(s[5..9])` must not be 0, else report
   `Structure`.
5. Accept.

## Pseudocode

```text
function validate_compact(s):
    if not is_upper_alnum(s):
        report Characters                                      # Characters
    if len(s) != 10:
        report Length                                          # Length
    if not (is_upper(s[0..5]) and is_digits(s[5..9]) and is_upper(s[9..])):
        report Structure                                       # Structure
    if s[3] not in "ABCFGHJLPT" or field(s[5..9]) == 0:
        report Structure                                       # Structure
    accept
```

## Notes

- Non-ASCII input and lower-case letters fail step 1, so they are always reported as
  `Characters`; so is the empty string. Length is measured after that check, when `s` is ASCII.
- Status letters: A association of persons, B body of individuals, C company, F firm,
  G government, H Hindu undivided family, J artificial juridical person, L local authority,
  P individual, T trust.
- `ABCPE12345` (digit last), `ABCXE1234F` (status X) and `ABCPE0000F` (serial 0000) are all
  `Structure`; the check letter at position 9 may be any upper-case letter.
