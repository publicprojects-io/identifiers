## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

RENAP does not publish the check-digit formula, so the check digit `s[8]` is not verified; the
department and the municipality are.

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 13, else report `Length`. This is `check_digits(s, [13])`.
2. **Department.** `department = field(s[9..11])` must be 1 to 22, else report `Structure`.
3. **Municipality.** `municipality = field(s[11..13])` must be 1 to
   `MUNICIPALITIES[department - 1]`, else report `Structure`.
4. Accept.

## Pseudocode

```text
function validate_compact(s):
    MUNICIPALITIES = [17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11,
                      11, 7, 17]
    check_digits(s, [13])                                      # Characters, Length
    department = field(s[9..11])
    municipality = field(s[11..13])
    if not (1 <= department <= 22):
        report Structure                                       # Structure
    if not (1 <= municipality <= MUNICIPALITIES[department - 1]):
        report Structure                                       # Structure
    accept
```

## Notes

- Municipalities per department: 01 17, 02 8, 03 16, 04 16, 05 13, 06 14, 07 19, 08 8, 09 24,
  10 21, 11 9, 12 30, 13 32, 14 21, 15 8, 16 17, 17 14, 18 5, 19 11, 20 11, 21 7, 22 17.
- `s[0..8]` (sequence) and `s[8]` (check digit) are not checked.
- Examples: `2643138600117` is valid; `2643138602301` (department 23) and `2643138600118`
  (municipality 18 of 17) are `Structure`.
- Non-ASCII input fails step 1, so it is always `Characters`; so is the empty string.
