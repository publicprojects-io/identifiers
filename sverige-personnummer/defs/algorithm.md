## Steps

The input `s` is the compact form of the value as produced by the custom normalization below
(see also [Normalization](format.md#normalization)).

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 10 or 12, else report `Length`. This is
   `check_digits(s, [10, 12])`.
2. **Ten-digit form.** `ten = s[2..]` when `len(s)` is 12 (drop the two century digits),
   otherwise `ten = s`.
3. **Month and day.** `mm = field(ten[2..4])`, `dd = field(ten[4..6])`. If `dd > 60`
   (samordningsnummer), subtract 60 from `dd`.
4. **Date.** For a 12-digit `s`, `is_calendar_date(field(s[0..4]), mm, dd)` must hold. For a
   10-digit `s`, `mm` must be 1 to 12 and `dd` 1 to 31 (no calendar, no leap-year check).
   Otherwise report `Date`.
5. **Luhn.** `luhn_valid(ten)` must hold (the Luhn check over the ten-digit form only; the
   century digits of the long form are not part of it), else report `Checksum`.
6. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [10, 12])                                  # Characters, Length
    ten = s[2..] if len(s) == 12 else s
    mm = field(ten[2..4])
    dd = field(ten[4..6])
    if dd > 60:
        dd = dd - 60
    if len(s) == 12:
        date_ok = is_calendar_date(field(s[0..4]), mm, dd)
    else:
        date_ok = (1 <= mm <= 12) and (1 <= dd <= 31)
    if not date_ok:
        report Date                                            # Date
    if not luhn_valid(ten):
        report Checksum                                        # Checksum
    accept
```

## Custom normalization

`compact(value)` replaces the default rule: first `strip_separators(value)` (remove every
space, dot, dash and slash), then remove every `+` as well. The `+` that replaces `-` for people
aged 100 or more carries no information the digits need. Nothing else is changed (no
re-casing, no other characters removed).

```text
function compact(value):
    return strip_separators(value) with every "+" removed
```

## Notes

- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
- Day 60 stays 60 and is `Date`; days 61 to 91 become 1 to 31; days 92 to 99 become 32 to 39
  and are `Date`.
- In the ten-digit form an impossible day of a real month (for example 31 February, `0231`)
  passes the date step, since only the ranges are checked.
- The twelve-digit form checks the full date with its four-digit year, leap years included,
  but its first two digits are otherwise unchecked and outside the Luhn sum.
