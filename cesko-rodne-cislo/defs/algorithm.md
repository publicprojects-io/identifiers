## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 9 or 10, else report `Length`. This is
   `check_digits(s, [9, 10])`.
2. **Fields.** `yy = field(s[0..2])`, `month = field(s[2..4])`, `day = field(s[4..6])`.
3. **Old format.** If `len(s)` is 9 and `yy >= 54`, report `Structure` (nine-digit numbers
   were only issued before 1954).
4. **Month offsets.** If `month > 50` subtract 50 (women); then, if `month > 20`, subtract 20
   (the extra offset used since 2004).
5. **Date.** The year is `2000 + yy` when `len(s)` is 10 and `yy < 54`, otherwise `1900 + yy`.
   `is_calendar_date(year, month, day)` must hold, else report `Date`.
6. **Nine digits.** If `len(s)` is 9, accept (no check digit).
7. **Check digit.** Accept if `number(s)` is divisible by 11, or if `number(s[0..9]) mod 11` is
   10 and `number(s[9..10])` is 0; otherwise report `Checksum`.
8. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [9, 10])                                   # Characters, Length
    yy = field(s[0..2])
    month = field(s[2..4])
    day = field(s[4..6])
    if len(s) == 9 and yy >= 54:
        report Structure                                       # Structure
    if month > 50: month = month - 50
    if month > 20: month = month - 20
    year = 2000 + yy if (len(s) == 10 and yy < 54) else 1900 + yy
    if not is_calendar_date(year, month, day):
        report Date                                            # Date
    if len(s) == 9:
        accept
    first9 = number(s[..9])
    check = number(s[9..])
    if number(s) mod 11 == 0 or (first9 mod 11 == 10 and check == 0):
        accept
    report Checksum                                            # Checksum
```

## Notes

- Month values after the offsets: 01-12 men, 51-62 women, 21-32 men and 71-82 women with the
  2004 extra offset. Others are `Date`: for example 50 becomes 30, 00 stays 0, 13-20 stay as
  they are. The offsets are removed whatever the year.
- The ten-digit value fits in an unsigned 64-bit integer, so `number` never saturates here.
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
