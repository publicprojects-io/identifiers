---
title: "Identifier: National Identity Document (DNI) (Peru)"
identifier: peru-documento-nacional-de-identidad
version: 0.1.0
status: accepted
---

# Identifier: National Identity Document (DNI) (Peru)

| | |
|---|---|
| Country | Peru |
| Country (native) | Perú |
| ISO 3166 code | `PE` |
| Identifier | National Identity Document (DNI) |
| Native name | Documento Nacional de Identidad (DNI) |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

## Description

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

## Where it is found

Printed on the front of the DNI card issued by RENIEC, and asked for in almost every dealing with the state, a bank or a health service.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Documento Nacional de Identidad (Perú)](https://es.wikipedia.org/wiki/Documento_Nacional_de_Identidad_(Per%C3%BA))
- Lily Design System `peru-documento-nacional-de-identidad-input` and `peru-documento-nacional-de-identidad-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`peru-documento-nacional-de-identidad`](https://github.com/publicprojects-io/peru-documento-nacional-de-identidad/tree/main/implementations/rust).
