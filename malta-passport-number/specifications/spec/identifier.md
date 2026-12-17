---
title: "Identifier: National Passport Number (Malta)"
identifier: malta-passport-number
version: 0.1.0
status: accepted
---

# Identifier: National Passport Number (Malta)

| | |
|---|---|
| Country | Malta |
| Country (native) | Malta |
| ISO 3166 code | `MT` |
| Identifier | National Passport Number |
| Native name | Numru tal-Passaport |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length` |

## Description

Seven numerical digits, issued by Identity Malta (formerly the Civil Registration Directorate).

## Where it is found

Maltese passport (Passaport) issued by Identity Malta.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Maltese passport](https://en.wikipedia.org/wiki/Maltese_passport)
- Lily Design System `malta-passport-number-input` and `malta-passport-number-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`malta-passport-number`](https://github.com/publicprojects-io/malta-passport-number/tree/main/implementations/rust).
