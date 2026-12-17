---
title: "Identifier: Social Security Identification Sign (TAJ) (Hungary)"
identifier: magyarorszag-taj-szam
version: 0.1.1
status: accepted
---

# Identifier: Social Security Identification Sign (TAJ) (Hungary)

| | |
|---|---|
| Country | Hungary |
| Country (native) | Magyarország |
| ISO 3166 code | `HU` |
| Identifier | Social Security Identification Sign (TAJ) |
| Native name | Társadalombiztosítási Azonosító Jel (TAJ) |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

## Description

Nine digits, displayed as SSS SSS SSK. The first eight digits are a simple issued-in-order serial number; the ninth is a check digit computed by multiplying the first eight digits by alternating weights 3 and 7, summing the products, and taking the result Modulus 10 — an algorithm unique to Hungary, distinct from Luhn.

## Where it is found

Printed on the TAJ card and required at every doctor visit, pharmacy, and hospital admission under Hungary's National Health Insurance Fund (NEAK).

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Társadalombiztosítási azonosító jel](https://hu.wikipedia.org/wiki/T%C3%A1rsadalombiztos%C3%ADt%C3%A1si_azonos%C3%ADt%C3%B3_jel)
- Lily Design System `magyarorszag-taj-szam-input` and `magyarorszag-taj-szam-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`magyarorszag-taj-szam`](https://github.com/publicprojects-io/magyarorszag-taj-szam/tree/main/implementations/rust).
