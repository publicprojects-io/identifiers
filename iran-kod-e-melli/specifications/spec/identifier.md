---
title: "Identifier: National Code (Iran)"
identifier: iran-kod-e-melli
version: 0.1.1
status: accepted
---

# Identifier: National Code (Iran)

| | |
|---|---|
| Country | Iran |
| Country (native) | ایران (Īrān) |
| ISO 3166 code | `IR` |
| Identifier | National Code |
| Native name | کد ملی (Kod-e Melli) |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Checksum` |

## Description

Ten digits whose last digit is a check digit. The first nine digits are multiplied by 10,9,8,7,6,5,4,3,2 and summed; with r the sum's Modulus-11 remainder, the check digit is r when r is less than 2, otherwise 11 minus r. A number whose ten digits are all the same is never valid.

## Where it is found

Printed on the National Card (کارت ملی) and on the birth certificate, and asked for by banks, insurers, hospitals and government services.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Iranian identity card](https://en.wikipedia.org/wiki/Iranian_identity_card)
- Lily Design System `iran-kod-e-melli-input` and `iran-kod-e-melli-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`iran-kod-e-melli`](https://github.com/publicprojects-io/iran-kod-e-melli/tree/main/implementations/rust).
