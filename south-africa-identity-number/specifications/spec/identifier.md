---
title: "Identifier: South African Identity Number (South Africa)"
identifier: south-africa-identity-number
version: 0.1.1
status: accepted
---

# Identifier: South African Identity Number (South Africa)

| | |
|---|---|
| Country | South Africa |
| Country (native) | South Africa |
| ISO 3166 code | `ZA` |
| Identifier | South African Identity Number |
| Native name | South African Identity Number |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Date`, `Structure`, `Checksum` |

## Description

Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0 citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.

## Where it is found

Printed on the South African Smart ID Card / green bar-coded ID book, and required to register for both public (NHI-track) and private medical aid schemes.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [South African identity card](https://en.wikipedia.org/wiki/South_African_identity_card)
- Lily Design System `south-africa-identity-number-input` and `south-africa-identity-number-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`south-africa-identity-number`](https://github.com/publicprojects-io/south-africa-identity-number/tree/main/implementations/rust).
