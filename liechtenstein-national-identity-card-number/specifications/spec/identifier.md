---
title: "Identifier: National Identity Card Number (Liechtenstein)"
identifier: liechtenstein-national-identity-card-number
version: 0.1.0
status: accepted
---

# Identifier: National Identity Card Number (Liechtenstein)

| | |
|---|---|
| Country | Liechtenstein |
| Country (native) | Liechtenstein |
| ISO 3166 code | `LI` |
| Identifier | National Identity Card Number |
| Native name | Identitätskarten-Nummer |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

## Description

Combination of 2 letters and 8 numbers, for example ID022143586. The number is regenerated on each renewal of the identity card.

## Where it is found

Liechtenstein national identity card (Identitätskarte) issued by the Office of Civil Affairs (Amt für Zivilstandswesen).

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [National identity card](https://en.wikipedia.org/wiki/National_identity_card)
- Lily Design System `liechtenstein-national-identity-card-number-input` and `liechtenstein-national-identity-card-number-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`liechtenstein-national-identity-card-number`](https://github.com/publicprojects-io/liechtenstein-national-identity-card-number/tree/main/implementations/rust).
