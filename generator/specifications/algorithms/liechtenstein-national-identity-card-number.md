## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

This identifier is checked for format only: no check digit is published, so no checksum is
applied. Two layouts are accepted: two upper-case letters and eight digits (the published
format) or two letters and nine digits (the published example `ID022143586`).

1. **Layout 2+8.** Run `letters_then_digits(s, 2, 8)`. If it accepts, accept.
2. **Layout 2+9.** Otherwise run `letters_then_digits(s, 2, 9)` and return its result: accept,
   or report the `Characters`, `Length` or `Structure` it reports. The error of the first
   attempt is discarded.
3. Accept.

### letters_then_digits

`letters_then_digits(s, letters, digits)` checks that `s` is exactly `letters` upper-case
letters followed by `digits` digits, in this order:

1. `is_upper_alnum(s)` must hold (non-empty, only ASCII digits and upper-case letters), else
   report `Characters`.
2. `len(s)` must equal `letters + digits`, else report `Length` (`s` is ASCII after the first
   rule, so this counts characters).
3. `is_upper(s[0..letters])` and `is_digits(s[letters..])` must both hold, else report
   `Structure`.

```text
function letters_then_digits(s, letters, digits):
    if not is_upper_alnum(s):
        report Characters                                      # Characters
    if len(s) != letters + digits:
        report Length                                          # Length
    if not (is_upper(s[..letters]) and is_digits(s[letters..])):
        report Structure                                       # Structure
    accept
```

## Pseudocode

```text
function validate_compact(s):
    if letters_then_digits(s, 2, 8) accepts:
        accept
    letters_then_digits(s, 2, 9)                               # Characters, Length, Structure
    accept
```

## Notes

- Because only the second attempt's error is reported, a ten-character value with a letter
  or digit out of place (for example `ID0221435A`) is reported as `Length` (it is not eleven characters long), not `Structure`.
  An eleven-character value with a misplaced character is `Structure`; any length other than
  10 or 11 is `Length`.
- Lower-case letters and non-ASCII characters are `Characters` in both attempts.
