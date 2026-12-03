## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 13, else report `Length`. This is `check_digits(s, [13])`.
2. **First digit.** `d = digits_of(s)`. `d[0]` must not be 0, else report `Structure`.
3. **County.** `county = field(s[7..9])` must be 1 to 46, 51 or 52, else report `Structure`.
4. **Date.** `month = field(s[3..5])`, `day = field(s[5..7])`. Century from `d[0]`: 1 or 2 the
   1900s, 3 or 4 the 1800s, 5 or 6 the 2000s, 7 to 9 unknown. With a century,
   `is_calendar_date(century + field(s[1..3]), month, day)` must hold; without one,
   `is_month_day(month, day)` (29 February always allowed). Otherwise report `Date`.
5. **Check digit.** `remainder = weighted_sum(d, [2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9]) mod 11`
   over `d[0]` to `d[11]`; a remainder of 10 is written as 1. It must equal `d[12]`, else
   report `Checksum`.
6. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [13])                                      # Characters, Length
    d = digits_of(s)
    if d[0] == 0:
        report Structure                                       # Structure
    county = field(s[7..9])
    if not ((1 <= county <= 46) or county == 51 or county == 52):
        report Structure                                       # Structure
    month = field(s[3..5])
    day = field(s[5..7])
    if d[0] in [1, 2]: century = 1900
    else if d[0] in [3, 4]: century = 1800
    else if d[0] in [5, 6]: century = 2000
    else: century = none
    if century != none:
        date_ok = is_calendar_date(century + field(s[1..3]), month, day)
    else:
        date_ok = is_month_day(month, day)
    if not date_ok:
        report Date                                            # Date
    remainder = weighted_sum(d, [2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9]) mod 11
    check = 1 if remainder == 10 else remainder
    if check != d[12]:
        report Checksum                                        # Checksum
    accept
```

## Notes

- The structure rules (first digit, county) run before the date: a bad county with a bad date
  is `Structure`.
- Layout: `d[0]` sex and century, `s[1..7]` YYMMDD, `s[7..9]` county, `s[9..12]` serial,
  `s[12]` check digit.
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
