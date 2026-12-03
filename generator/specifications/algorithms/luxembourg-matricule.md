## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 13, else report `Length`. This is `check_digits(s, [13])`.
2. **Date.** `is_calendar_date(field(s[0..4]), field(s[4..6]), field(s[6..8]))` (YYYYMMDD)
   must hold, else report `Date`.
3. **Check digits.** `luhn_valid(s[0..12])` (position 12 is a Luhn check over positions 1 to
   11) and `verhoeff_valid(s[0..11] + s[12])` (position 13 is a Verhoeff check over the same
   eleven digits, skipping the Luhn digit) must both hold; if either fails, report `Checksum`.
4. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [13])                                      # Characters, Length
    if not is_calendar_date(field(s[0..4]), field(s[4..6]), field(s[6..8])):
        report Date                                            # Date
    luhn = luhn_valid(s[..12])
    verhoeff = verhoeff_valid(s[..11] + s[12..])
    if not (luhn and verhoeff):
        report Checksum                                        # Checksum
    accept
```

## Notes

- Examples: `1893120105732` is valid; `1893120105742` (Luhn digit changed) and
  `1893120105733` (Verhoeff digit changed) are `Checksum`; `1893130105732` (month 13) is `Date`.
- Year 0000 is accepted by `is_calendar_date` if month and day are real (it is a leap year).
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
