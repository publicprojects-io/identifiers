## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [10])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 10, else report
   `Length`.
2. **Not one repeated digit.** If all ten characters equal `s[0]` (such as `0000000000` or
   `1111111111`), report `Structure`.
3. **Check digit.** Let `d = digits_of(s)` and
   `remainder = weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) mod 11` (the first nine digits).
   The check is `remainder` itself when it is 0 or 1, else `11 - remainder`. It must equal
   `d[9]`, else report `Checksum`.
4. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [10])                      # Characters, Length
    if every character of s equals s[0]:
        report Structure                       # Structure
    d = digits_of(s)
    remainder = weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) mod 11
    check = remainder if remainder < 2 else 11 - remainder
    if check != d[9]:
        report Checksum                        # Checksum
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`.
- The repeated-digit rule fires before the checksum, so ten identical digits are `Structure` even
  though some of them satisfy the checksum.
- Worked example: `0499370899`: 0·10 + 4·9 + 9·8 + 9·7 + 3·6 + 7·5 + 0·4 + 8·3 + 9·2 = 266;
  266 mod 11 = 2; 11 - 2 = 9, matching the tenth digit.
