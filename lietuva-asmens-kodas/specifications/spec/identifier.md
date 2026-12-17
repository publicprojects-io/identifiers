---
title: "Identifier: Personal Code (Lithuania)"
identifier: lietuva-asmens-kodas
version: 0.1.1
status: accepted
---

# Identifier: Personal Code (Lithuania)

| | |
|---|---|
| Country | Lithuania |
| Country (native) | Lietuva |
| ISO 3166 code | `LT` |
| Identifier | Personal Code |
| Native name | Asmens kodas (AK) |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date`, `Checksum` |

## Description

Eleven digits in the form GYYMMDDNNNC: G encodes sex and century of birth (3/5 for men born in the 20th/21st century, 4/6 for women born in the 20th/21st century); YYMMDD is the date of birth; NNN is a serial number; and C is a Modulus-11 check digit.

## Where it is found

Lithuanian ID card (Asmens tapatybės kortelė), passport, driving licence, residence permit, and most government correspondence.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [National identification number — Lithuania](https://en.wikipedia.org/wiki/National_identification_number#Lithuania)
- Lily Design System `lietuva-asmens-kodas-input` and `lietuva-asmens-kodas-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`lietuva-asmens-kodas`](https://github.com/publicprojects-io/lietuva-asmens-kodas/tree/main/implementations/rust).
