## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [9])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 9, else report
   `Length`.
2. **Area, group and serial.** Let `area = field(s[0..3])`. Report `Structure` if any of these
   holds: `area` is 0; `area` is 666; `area` is 900 or more; the group `s[3..5]` is `00`; the
   serial `s[5..9]` is `0000`.
3. Accept. There is no check digit, so no `Checksum` is ever reported.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [9])                       # Characters, Length
    area = field(s[0..3])
    if area == 0 or area == 666 or area >= 900 or s[3..5] == "00" or s[5..] == "0000":
        report Structure                       # Structure
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`.
- Areas 900 to 999 are reserved (they are used by ITINs), so an ITIN is `Structure` here.
- Worked example: `123-45-6789` compacts to `123456789`: area 123, group 45, serial 6789, so it
  is accepted.
