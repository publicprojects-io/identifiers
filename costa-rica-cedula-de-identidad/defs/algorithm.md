## Steps

The input `s` is the compact form of the value as produced by the custom normalization below
(see also [Normalization](format.md#normalization)).

There is no check digit, so no checksum is applied.

1. **Characters and length.** Every character of `s` must be an ASCII digit, else report
   `Characters`; `len(s)` must be 9 or 10, else report `Length`. This is
   `check_digits(s, [9, 10])`.
2. **Leading zero.** If `len(s)` is 10, `s` must start with `0`, else report `Structure`; drop
   that `0`, leaving nine digits.
3. **Province.** The (remaining) nine digits must not start with `0` (province 0 does not
   exist), else report `Structure`.
4. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [9, 10])                                   # Characters, Length
    if len(s) == 10:
        if s[0] != "0":
            report Structure                                   # Structure
        s = s[1..]
    if s[0] == "0":
        report Structure                                       # Structure
    accept
```

## Custom normalization

`compact(value)` replaces the default rule. It reads the dashed written form P-TTTT-AAAA part
by part, zero-padding the volume (tomo) and entry (asiento), and otherwise falls back to the
default rule.

1. Let `t` be `value` with leading and trailing white space removed, as Rust `str::trim` does:
   every character with the Unicode `White_Space` property (space, tab, line feed, carriage
   return, no-break space U+00A0, ideographic space U+3000, and the others) is removed from
   both ends; nothing inside is touched.
2. Split `t` on every `-` into parts (empty parts are kept: `"1--2"` gives three parts, one
   empty).
3. If there are exactly 3 parts, each part satisfies `is_digits` (non-empty, ASCII digits
   only), the first part is exactly 1 character long, and the second and third are at most 4
   characters long each: return the first part, then the second left-padded with `0` to 4
   digits, then the third left-padded with `0` to 4 digits (always 9 digits).
4. Otherwise return `strip_separators(value)`: the original, untrimmed value with every space,
   dot, dash and slash removed.

```text
function compact(value):
    t = trim_unicode_white_space(value)
    parts = split(t, "-")
    if len(parts) == 3
       and is_digits(parts[0]) and is_digits(parts[1]) and is_digits(parts[2])
       and len(parts[0]) == 1 and len(parts[1]) <= 4 and len(parts[2]) <= 4:
        return parts[0] + left_pad(parts[1], 4, "0") + left_pad(parts[2], 4, "0")
    return strip_separators(value)
```

`left_pad(p, 4, "0")` prepends `0` characters until `p` is 4 characters long (a 4-digit part
is unchanged).

## Notes

- `1-613-584` becomes `106130584` and is valid; `0106130584` is valid (leading zero dropped);
  `0006130584` is `Structure` (province 0 after dropping the zero), as is `0-613-584`.
- The fallback works on the untrimmed value, so white space other than a plain space (a tab,
  a no-break space) at either end of an undashed value survives normalization and is
  `Characters`. A dashed value with such white space at the ends is trimmed and accepted.
- Spaces inside the dashed form (`1 - 613 - 584`) make the parts non-digit, so the fallback
  strips everything to `1613584`, which is `Length`.
- A dashed value whose parts are too long (for example `1-12345-1`) falls back and is judged
  on its stripped digits (`1123451`, `Length`).
