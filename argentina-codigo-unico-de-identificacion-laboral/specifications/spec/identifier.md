---
title: "Identifier: Unique Labour Identification Code (CUIL) (Argentina)"
identifier: argentina-codigo-unico-de-identificacion-laboral
version: 0.1.1
status: accepted
---

# Identifier: Unique Labour Identification Code (CUIL) (Argentina)

| | |
|---|---|
| Country | Argentina |
| Country (native) | Argentina |
| ISO 3166 code | `AR` |
| Identifier | Unique Labour Identification Code (CUIL) |
| Native name | Código Único de Identificación Laboral (CUIL) |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Checksum` |

## Description

Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20 male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI (national identity document) number, and a Modulus-11 check digit computed over the ten preceding digits.

## Where it is found

Printed on the CUIL confirmation letter issued by ANSES, and required to register with an obra social (health-insurance fund) and for all employment and pension records.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Código Único de Identificación Laboral](https://en.wikipedia.org/wiki/C%C3%B3digo_%C3%9Anico_de_Identificaci%C3%B3n_Laboral)
- Lily Design System `argentina-codigo-unico-de-identificacion-laboral-input` and `argentina-codigo-unico-de-identificacion-laboral-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`argentina-codigo-unico-de-identificacion-laboral`](https://github.com/publicprojects-io/argentina-codigo-unico-de-identificacion-laboral/tree/main/implementations/rust).
