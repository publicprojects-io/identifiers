---
title: "Identifier: National Passport Number (Slovakia)"
identifier: slovensko-pas
version: 0.1.1
status: accepted
---

# Identifier: National Passport Number (Slovakia)

| | |
|---|---|
| Country | Slovakia |
| Country (native) | Slovensko |
| ISO 3166 code | `SK` |
| Identifier | National Passport Number |
| Native name | Cestovný pas |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

## Description

Nine characters in the format XXNNNNNNN — two block letters followed by seven digits — with a ten-year validity.

## Where it is found

Slovak passport (Cestovný pas); citizens who hold two passports simultaneously will only find the document number on the first one.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Slovak passport](https://en.wikipedia.org/wiki/Slovak_passport)
- Lily Design System `slovensko-pas-input` and `slovensko-pas-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`slovensko-pas`](https://github.com/publicprojects-io/slovensko-pas/tree/main/implementations/rust).
