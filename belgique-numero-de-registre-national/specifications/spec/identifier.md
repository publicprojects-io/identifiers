---
title: "Identifier: National Register Number (NRN) (Belgium)"
identifier: belgique-numero-de-registre-national
version: 0.1.0
status: accepted
---

# Identifier: National Register Number (NRN) (Belgium)

| | |
|---|---|
| Country | Belgium |
| Country (native) | Belgique / België / Belgien |
| ISO 3166 code | `BE` |
| Identifier | National Register Number (NRN) |
| Native name | Numéro de Registre National / Rijksregisternummer (NRN) |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Date`, `Structure`, `Checksum` |

## Description

Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.

## Where it is found

Belgian electronic identity card (eID), SIS social-security card, passport, residence permit, and tax/health correspondence.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [National identification number — Belgium](https://en.wikipedia.org/wiki/National_identification_number#Belgium)
- Lily Design System `belgique-numero-de-registre-national-input` and `belgique-numero-de-registre-national-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`belgique-numero-de-registre-national`](https://github.com/publicprojects-io/belgique-numero-de-registre-national/tree/main/implementations/rust).
