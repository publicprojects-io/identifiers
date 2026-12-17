---
title: "Identifier: Unique Master Citizen Number (EMŠO) (Slovenia)"
identifier: slovenija-emso
version: 0.1.1
status: accepted
---

# Identifier: Unique Master Citizen Number (EMŠO) (Slovenia)

| | |
|---|---|
| Country | Slovenia |
| Country (native) | Slovenija |
| ISO 3166 code | `SI` |
| Identifier | Unique Master Citizen Number (EMŠO) |
| Native name | Enotna Matična Številka Občana (EMŠO) |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Date`, `Checksum` |

## Description

Thirteen digits in the form DDMMYYY-RR-GGGC: seven-digit date of birth (last three digits of the year), a two-digit registry/republic code (50/59 for Slovenia after 18 February 1999, with 10–19 Bosnia and Herzegovina, 20–29 Montenegro, 30–39 Croatia, 40–49 Macedonia, 70–79 Serbia, 80–89 Autonomous Province of Vojvodina, 90–99 Kosovo for pre-1999 issuance), three digits combining sex and serial number (000–499 male, 500–999 female), and a weighted Modulus-11 check digit defined in Article 4 of the Regulation on the way of assigning the personal identification number.

## Where it is found

Slovenian Personal Identity Card (Osebna izkaznica), passport, birth certificate, and tax records.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Unique Master Citizen Number](https://en.wikipedia.org/wiki/Unique_Master_Citizen_Number)
- Lily Design System `slovenija-emso-input` and `slovenija-emso-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`slovenija-emso`](https://github.com/publicprojects-io/slovenija-emso/tree/main/implementations/rust).
