## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 11, else report `Length`. This is `check_digits(s, [11])`.
2. **Day and month.** `d = digits_of(s)`, `day = field(s[0..2])`, `month = field(s[2..4])`.
   If `day > 40` (D-number) subtract 40 from `day`; if `month > 40` (H-number) subtract 40
   from `month`.
3. **Century.** `yy = field(s[4..6])`, `serial = field(s[6..9])`, tested in this order:
   `serial < 500` gives 1900; else `serial < 750` and `yy >= 54` gives 1800; else
   `serial >= 900` and `yy >= 40` gives 1900; else `yy < 40` gives 2000; otherwise report
   `Date` (an individual-number/year combination never allocated).
4. **Date.** `is_calendar_date(century + yy, month, day)` must hold, else report `Date`.
5. **Check digits.** With `k(weights) = 11 - weighted_sum(d, weights) mod 11`, where 11 is
   replaced by 0 (10 is kept): `k1 = k([3, 7, 6, 1, 8, 9, 4, 5, 2])` over `d[0..9]`,
   `k2 = k([5, 4, 3, 2, 7, 6, 5, 4, 3, 2])` over `d[0..10]` (the written tenth digit, not
   `k1`). Accept only if `k1 == d[9]`, `k2 == d[10]`, `k1 != 10` and `k2 != 10`; otherwise
   report `Checksum`.
6. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [11])                                      # Characters, Length
    d = digits_of(s)
    day = field(s[0..2])
    month = field(s[2..4])
    if day > 40: day = day - 40
    if month > 40: month = month - 40
    yy = field(s[4..6])
    serial = field(s[6..9])
    if serial < 500: century = 1900
    else if serial < 750 and yy >= 54: century = 1800
    else if serial >= 900 and yy >= 40: century = 1900
    else if yy < 40: century = 2000
    else: report Date                                          # Date
    if not is_calendar_date(century + yy, month, day):
        report Date                                            # Date
    k(weights):
        n = 11 - weighted_sum(d, weights) mod 11
        return 0 if n == 11 else n
    k1 = k([3, 7, 6, 1, 8, 9, 4, 5, 2])
    k2 = k([5, 4, 3, 2, 7, 6, 5, 4, 3, 2])
    if k1 == d[9] and k2 == d[10] and k1 != 10 and k2 != 10:
        accept
    report Checksum                                            # Checksum
```

## Notes

- Century table (first match wins): 000-499 the 1900s; 500-749 with year 54-99 the 1800s;
  900-999 with year 40-99 the 1900s; 500-999 with year 00-39 the 2000s. So 500-749 with year
  40-53 and 750-899 with year 40-99 are `Date`.
- Day 41-71 is a D-number day; month 41-52 an H-number month. A day or month of exactly 40 is
  left as is and fails the date.
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
