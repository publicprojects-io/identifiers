---
title: "Identifier: National Number (Libya)"
identifier: libya-al-raqm-al-watani
version: 0.1.1
status: accepted
---

# Identifier: National Number (Libya)

| | |
|---|---|
| Country | Libya |
| Country (native) | ليبيا (Lībiyā) |
| ISO 3166 code | `LY` |
| Identifier | National Number |
| Native name | الرقم الوطني (al-Raqm al-Waṭanī) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

## Description

Twelve digits under Law 8 of 2014: a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

## Where it is found

Printed on the family book, birth certificate and passport, and asked for by salary, banking and civil registry services.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `libya-al-raqm-al-watani-input` and `libya-al-raqm-al-watani-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`libya-al-raqm-al-watani`](https://github.com/publicprojects-io/libya-al-raqm-al-watani/tree/main/implementations/rust).
