---
title: "Identifier: National Passport Number (Romania)"
identifier: romania-pasaport
version: 0.1.1
status: accepted
---

# Identifier: National Passport Number (Romania)

| | |
|---|---|
| Country | Romania |
| Country (native) | România |
| ISO 3166 code | `RO` |
| Identifier | National Passport Number |
| Native name | Paşaport |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

## Description

Eight characters: positions 1 and 2 are letters [A-Z] and positions 3–8 are digits [0-9].

## Where it is found

Romanian passport (Paşaport), printed on the data page.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Romanian passport](https://en.wikipedia.org/wiki/Romanian_passport)
- Lily Design System `romania-pasaport-input` and `romania-pasaport-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`romania-pasaport`](https://github.com/publicprojects-io/romania-pasaport/tree/main/implementations/rust).
