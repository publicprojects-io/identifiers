---
title: "Identifier: MyKad Number (NRIC) (Malaysia)"
identifier: malaysia-kad-pengenalan
version: 0.1.0
status: accepted
---

# Identifier: MyKad Number (NRIC) (Malaysia)

| | |
|---|---|
| Country | Malaysia |
| Country (native) | Malaysia |
| ISO 3166 code | `MY` |
| Identifier | MyKad Number (NRIC) |
| Native name | Nombor Kad Pengenalan (MyKad) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Date` |

## Description

Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit code for the place of birth (a state or a country), and a four-digit serial whose last digit is odd for a male and even for a female. There is no check digit.

## Where it is found

Printed on the MyKad identity card, and asked for by hospitals, banks, schools, employers and government services.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [MyKad](https://en.wikipedia.org/wiki/MyKad)
- Lily Design System `malaysia-kad-pengenalan-input` and `malaysia-kad-pengenalan-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`malaysia-kad-pengenalan`](https://github.com/publicprojects-io/malaysia-kad-pengenalan/tree/main/implementations/rust).
