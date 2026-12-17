---
title: "Identifier: Taxpayer Identification Number (VOEN) (Azerbaijan)"
identifier: azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
version: 0.1.1
status: accepted
---

# Identifier: Taxpayer Identification Number (VOEN) (Azerbaijan)

| | |
|---|---|
| Country | Azerbaijan |
| Country (native) | Azərbaycan |
| ISO 3166 code | `AZ` |
| Identifier | Taxpayer Identification Number (VOEN) |
| Native name | Vergi ödəyicisinin eyniləşdirmə nömrəsi (VÖEN) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

## Description

Ten digits issued by the State Tax Service: two digits for the territorial unit, a six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal person and 2 for a natural person. Individuals who are not registered taxpayers use their FIN instead.

## Where it is found

Printed on the taxpayer registration certificate and on invoices, and searchable in the State Tax Service taxpayer register.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-input` and `azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi`](https://github.com/publicprojects-io/azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi/tree/main/implementations/rust).
