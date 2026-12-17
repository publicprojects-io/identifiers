---
title: "Identifier: National Passport Number (Netherlands)"
identifier: nederland-paspoort-nummer
version: 0.1.1
status: accepted
---

# Identifier: National Passport Number (Netherlands)

| | |
|---|---|
| Country | Netherlands |
| Country (native) | Nederland |
| ISO 3166 code | `NL` |
| Identifier | National Passport Number |
| Native name | Paspoortnummer |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

## Description

Nine characters: positions 1 and 2 are uppercase letters [A-Z] except O; positions 3–8 are alphanumeric [A-Z][0-9] except O; position 9 is a digit [0-9].

## Where it is found

Dutch passport (Nederlands paspoort), printed on the data page and in the machine-readable zone.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Dutch passport](https://en.wikipedia.org/wiki/Dutch_passport)
- Lily Design System `nederland-paspoort-nummer-input` and `nederland-paspoort-nummer-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`nederland-paspoort-nummer`](https://github.com/publicprojects-io/nederland-paspoort-nummer/tree/main/implementations/rust).
