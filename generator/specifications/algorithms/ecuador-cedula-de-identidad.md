## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [10])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 10, else report
   `Length`.
2. **Province and third digit.** Let `d = digits_of(s)` and `province = field(s[0..2])`. The
   province must be 1 to 24 or exactly 30, and the third digit `d[2]` must be at most 5; if
   either fails, report `Structure`.
3. **Check digit.** For each of the first nine digits `d[i]` (`i` from 0 to 8), multiply by 2
   when `i` is even and by 1 when `i` is odd; if the product exceeds 9, subtract 9. Sum the
   results. The check `(10 - sum mod 10) mod 10` must equal `d[9]`, else report `Checksum`.
4. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [10])                      # Characters, Length
    d = digits_of(s)
    province = field(s[0..2])
    if not (1 <= province <= 24 or province == 30) or d[2] > 5:
        report Structure                       # Structure
    sum = 0
    for i from 0 to 8:
        product = d[i] * (2 if i mod 2 == 0 else 1)
        if product > 9:
            product = product - 9
        sum = sum + product
    if (10 - (sum mod 10)) mod 10 != d[9]:
        report Checksum                        # Checksum
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`.
- Province 00 and 25 to 29, 31 to 99 are `Structure`; a third digit of 6 to 9 is `Structure`.
- Worked example: `1710034065` has province 17 and third digit 1. The first nine digits
  1 7 1 0 0 3 4 0 6 become 2 7 2 0 0 3 8 0 3 (6·2 = 12 loses 9), summing to 25; the check is
  (10 - 5) mod 10 = 5, which equals the tenth digit, so it is accepted.
