## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters.** `is_upper_alnum(s)` must hold (non-empty, only ASCII digits and upper-case
   letters), else report `Characters`.
2. **Length.** `len(s)` must be 9, else report `Length` (`s` is ASCII after step 1).
3. **Shape.** `s[0]` and `s[1]` must be upper-case letters other than `D`, `F`, `I`, `Q`, `U`
   and `V`; `s[1]` must also not be `O`; `s[2..8]` must be digits (`is_digits`); `s[8]` must
   be `A`, `B`, `C` or `D`. The prefix `s[0..2]` must not be `BG`, `GB`, `KN`, `NK`, `NT`, `TN`
   or `ZZ`. If any rule fails, report `Structure`.
4. Accept (there is no check digit).

## Pseudocode

```text
function validate_compact(s):
    if not is_upper_alnum(s):
        report Characters                                      # Characters
    if len(s) != 9:
        report Length                                          # Length
    first_ok(c) = c in "A".."Z" and c not in "DFIQUV"
    shape = first_ok(s[0]) and first_ok(s[1]) and s[1] != "O"
            and is_digits(s[2..8]) and s[8] in "ABCD"
    if not shape or s[0..2] in ["BG", "GB", "KN", "NK", "NT", "TN", "ZZ"]:
        report Structure                                       # Structure
    accept
```

## Notes

- Lower-case letters and non-ASCII characters fail step 1 and are `Characters`.
- `O` is allowed as the first prefix letter but not the second.
