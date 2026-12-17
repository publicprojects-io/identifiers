---
title: "Identifier: Civil Registration Number (Mongolia)"
identifier: mongol-registriin-dugaar
version: 0.1.1
status: accepted
---

# Identifier: Civil Registration Number (Mongolia)

| | |
|---|---|
| Country | Mongolia |
| Country (native) | Монгол Улс (Mongol Uls) |
| ISO 3166 code | `MN` |
| Identifier | Civil Registration Number |
| Native name | Регистрийн дугаар (Registriin dugaar) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date` |

## Description

Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male, even female) and a control digit whose algorithm is not published.

## Where it is found

Printed on the Mongolian citizen identity card, passport and birth certificate, and on tax receipts.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `mongol-registriin-dugaar-input` and `mongol-registriin-dugaar-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`mongol-registriin-dugaar`](https://github.com/publicprojects-io/mongol-registriin-dugaar/tree/main/implementations/rust).
