## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 11, else report `Length`. This is `check_digits(s, [11])`.
2. **Month.** `month = field(s[2..4])`. It must be 0 to 12, 20 to 32 or 40 to 52, else
   report `Date`.
3. **Day.** `day = field(s[4..6])`. It must be at most 31, else report `Date`. The month/day
   pair is not checked against a calendar (00 is allowed for an unknown month or day).
4. **Serial.** `field(s[6..9])` must not be 0 (serial `000` is never issued), else report
   `Structure`.
5. **Check.** `check = number(s[9..11])`, `base = number(s[0..9])`. With
   `expected(n) = 97 - (n mod 97)` (a value from 1 to 97), the number is valid if
   `check == expected(base)` (born before 2000) or `check == expected(2000000000 + base)` (born
   in 2000 or later, a `2` prefixed to the nine digits); if neither holds, report `Checksum`.
6. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [11])                                      # Characters, Length
    month = field(s[2..4])
    day = field(s[4..6])
    if month > 12 and not (20 <= month <= 32) and not (40 <= month <= 52):
        report Date                                            # Date
    if day > 31:
        report Date                                            # Date
    if field(s[6..9]) == 0:
        report Structure                                       # Structure
    check = number(s[9..])
    base = number(s[..9])
    expected(n) = 97 - (n mod 97)
    if check == expected(base) or check == expected(2000000000 + base):
        accept
    report Checksum                                            # Checksum
```

## Notes

- Layout: `s[0..2]` YY, `s[2..4]` MM, `s[4..6]` DD, `s[6..9]` serial (odd men, even women),
  `s[9..11]` check.
- Month 00 means an unknown month; 20 to 32 and 40 to 52 are bis numbers (20 or 40 added to
  the month). Months 13 to 19, 33 to 39 and 53 to 99 are `Date`. The year is never checked and
  the month and day are not combined, so 31 February passes the date rules.
- The check is never 00, so a check field of `00` is always `Checksum`.
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
