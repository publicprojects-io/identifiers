---
title: "Identifier: Qatar ID Number (QID) (Qatar)"
identifier: qatar-al-raqm-al-shakhsi
version: 0.1.0
status: accepted
---

# Identifier: Qatar ID Number (QID) (Qatar)

| | |
|---|---|
| Country | Qatar |
| Country (native) | قطر (Qaṭar) |
| ISO 3166 code | `QA` |
| Identifier | Qatar ID Number (QID) |
| Native name | الرقم الشخصي (al-Raqm al-Shakhṣī) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

## Description

Eleven digits issued by the Ministry of Interior: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.

## Where it is found

Printed on the Qatar ID card for citizens and residents, and shown in the Metrash app.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `qatar-al-raqm-al-shakhsi-input` and `qatar-al-raqm-al-shakhsi-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`qatar-al-raqm-al-shakhsi`](https://github.com/publicprojects-io/qatar-al-raqm-al-shakhsi/tree/main/implementations/rust).
