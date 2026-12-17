## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 13, else report `Length`. This is `check_digits(s, [13])`.
2. **Date.** `d = digits_of(s)`, `yyy = field(s[4..7])`. The year is `2000 + yyy` when
   `yyy < 100`, otherwise `1000 + yyy`. `is_calendar_date(year, field(s[2..4]), field(s[0..2]))`
   must hold, else report `Date`.
3. **Check digit.** `check = 11 - weighted_sum(d, [7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) mod 11`
   over `d[0]` to `d[11]`, with 11 written as 0. If the check is 10 (never issued) or differs
   from `d[12]`, report `Checksum`.
4. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [13])                                      # Characters, Length
    d = digits_of(s)
    yyy = field(s[4..7])
    year = 2000 + yyy if yyy < 100 else 1000 + yyy
    if not is_calendar_date(year, field(s[2..4]), field(s[0..2])):
        report Date                                            # Date
    check = 11 - weighted_sum(d, [7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) mod 11
    if check == 11: check = 0
    if check == 10 or check != d[12]:
        report Checksum                                        # Checksum
    accept
```

## Notes

- Layout: `s[0..7]` DDMMYYY, `s[7..9]` region (not checked), `s[9..12]` serial, `s[12]` check.
- `yyy` 000-099 are 2000-2099; 100-999 are 1100-1999 (for example 976 is 1976).
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
