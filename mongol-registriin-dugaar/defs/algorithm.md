## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

`LETTERS` is the Mongolian Cyrillic upper-case alphabet, 35 letters (the 33 Russian letters plus
`Ө` and `Ү`): `АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ`. `letter(c)` is true when the character
`c` is one of them. Unlike every other identifier of the family, this one is **not** ASCII-only,
and its length is counted in **characters** (Unicode scalar values, that is code points), not in
UTF-8 bytes. Let `chars` be the sequence of characters of `s` and `count` its number of
characters.

1. **Characters.** `chars` must be non-empty and every character must be an ASCII digit `0` to
   `9` or satisfy `letter(c)`, else report `Characters`.
2. **Length.** `count` must be 10, else report `Length`. This is the number of characters, not
   `len(s)`: a valid value is 12 UTF-8 bytes long (each letter is 2 bytes).
3. **Layout.** `chars[0]` and `chars[1]` must satisfy `letter`, and `chars[2..10]` must all be
   ASCII digits, else report `Structure`.
4. **Birth date.** Let `d` be the eight digits `chars[2..10]` as an ASCII string (so byte and
   character positions in `d` coincide). `m = field(d[2..4])`. If `m > 20`, the year is
   `2000 + field(d[0..2])` and the month `m - 20`; otherwise the year is
   `1900 + field(d[0..2])` and the month `m`. `is_calendar_date(year, month, field(d[4..6]))`
   must hold, else report `Date`.
5. Accept.

## Pseudocode

```text
function validate_compact(s):
    LETTERS = "АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ"
    letter(c) = c is one of the characters of LETTERS
    chars = the characters (code points) of s, in order
    if chars is empty or some c in chars is neither an ASCII digit nor letter(c):
        report Characters                                      # Characters
    if number of characters in chars != 10:
        report Length                                          # Length
    if not (letter(chars[0]) and letter(chars[1]) and every c in chars[2..10] is an ASCII digit):
        report Structure                                       # Structure
    d = chars[2..10] joined into a string
    m = field(d[2..4])
    if m > 20:
        year = 2000 + field(d[0..2]); month = m - 20
    else:
        year = 1900 + field(d[0..2]); month = m
    if not is_calendar_date(year, month, field(d[4..6])):
        report Date                                            # Date
    accept
```

## Notes

### Letter table

| Letter | Code point | Letter | Code point | Letter | Code point |
| --- | --- | --- | --- | --- | --- |
| А | U+0410 | Й | U+0419 | Ү | U+04AE |
| Б | U+0411 | К | U+041A | Ф | U+0424 |
| В | U+0412 | Л | U+041B | Х | U+0425 |
| Г | U+0413 | М | U+041C | Ц | U+0426 |
| Д | U+0414 | Н | U+041D | Ч | U+0427 |
| Е | U+0415 | О | U+041E | Ш | U+0428 |
| Ё | U+0401 | Ө | U+04E8 | Щ | U+0429 |
| Ж | U+0416 | П | U+041F | Ъ | U+042A |
| З | U+0417 | Р | U+0420 | Ы | U+042B |
| И | U+0418 | С | U+0421 | Ь | U+042C |
|  |  | Т | U+0422 | Э | U+042D |
|  |  | У | U+0423 | Ю | U+042E |
|  |  |  |  | Я | U+042F |

That is U+0410 to U+042F (32 letters) plus U+0401 `Ё`, U+04E8 `Ө` and U+04AE `Ү`. Membership
is an exact code-point comparison: no case folding and no Unicode normalization. Lower-case
Cyrillic (`уб90010112`), Latin look-alikes (`UB90010112`, ASCII `B`, `O`, ...), other Cyrillic
letters (such as Ukrainian `І` U+0406) and decomposed forms (`Е` followed by U+0308 COMBINING
DIAERESIS instead of `Ё`) all fail step 1 and are `Characters`.

### Counting

- Step 1 runs over every character before any length is measured, so any character outside
  the 45 allowed ones (ASCII digits and `LETTERS`) is `Characters` whatever the length.
- Step 2 counts characters: `УБ9001011` (9 characters, 11 bytes) is `Length`, and a 10-digit
  ASCII string such as `1234567890` (10 characters) passes step 2 and is `Structure`. An
  implementation that counts UTF-8 bytes, or UTF-16 code units, gets these wrong; every
  allowed character is in the Basic Multilingual Plane, but a counting method must still be
  per code point because the count happens only after step 1 has rejected everything else.
- After step 3 the eight trailing characters are ASCII digits, so `field` over `d` works on
  bytes as usual.

### Dates

- A month field of 21 to 32 marks a birth in 2000 or later (month 1 to 12); 1 to 12 is the
  1900s. A month field of 0, 13 to 20 or above 32 gives an impossible month and is `Date`.
- The sex digit (`chars[8]`) and the control digit (`chars[9]`) are not checked.
- Examples: `УБ90010112` (1990-01-01) and `ӨҮ02270934` (2002-07-09) are valid; `У190010112` is
  `Structure`; `УБ90130112` is `Date`.
