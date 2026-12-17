---
title: "Identifier: Lithuanian Passport Number (Lithuania)"
identifier: lietuva-pasas
version: 0.1.0
status: accepted
---

# Identifier: Lithuanian Passport Number (Lithuania)

| | |
|---|---|
| Country | Lithuania |
| Country (native) | Lietuva |
| ISO 3166 code | `LT` |
| Identifier | Lithuanian Passport Number |
| Native name | Pasas |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length` |

## Description

Eight-digit passport-document number printed on the Lithuanian passport (the same document number form is also used on the national ID card).

## Where it is found

Lithuanian passport (Pasas) and national ID card issued by the Migration Department.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Lithuanian passport](https://en.wikipedia.org/wiki/Lithuanian_passport)
- Lily Design System `lietuva-pasas-input` and `lietuva-pasas-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`lietuva-pasas`](https://github.com/publicprojects-io/lietuva-pasas/tree/main/implementations/rust).
