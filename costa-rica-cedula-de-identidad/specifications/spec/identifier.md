---
title: "Identifier: Identity Card Number (Costa Rica)"
identifier: costa-rica-cedula-de-identidad
version: 0.1.1
status: accepted
---

# Identifier: Identity Card Number (Costa Rica)

| | |
|---|---|
| Country | Costa Rica |
| Country (native) | Costa Rica |
| ISO 3166 code | `CR` |
| Identifier | Identity Card Number |
| Native name | Cédula de Identidad (Cédula de Persona Física) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

## Description

A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading zeroes padded. It has no check digit, so only the parts and their lengths can be checked.

## Where it is found

Printed on the cédula issued by the Tribunal Supremo de Elecciones, and used for tax, banking and health services.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Cédula de identidad (Costa Rica)](https://es.wikipedia.org/wiki/C%C3%A9dula_de_identidad_(Costa_Rica))
- Lily Design System `costa-rica-cedula-de-identidad-input` and `costa-rica-cedula-de-identidad-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`costa-rica-cedula-de-identidad`](https://github.com/publicprojects-io/costa-rica-cedula-de-identidad/tree/main/implementations/rust).
