---
title: "Identifier: National Identification Number (Matricule) (Luxembourg)"
identifier: luxembourg-matricule
version: 0.1.0
status: accepted
---

# Identifier: National Identification Number (Matricule) (Luxembourg)

| | |
|---|---|
| Country | Luxembourg |
| Country (native) | Luxembourg |
| ISO 3166 code | `LU` |
| Identifier | National Identification Number (Matricule) |
| Native name | Numéro d'Identification Nationale (Matricule) |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Date`, `Checksum` |

## Description

Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

## Where it is found

Printed on the Luxembourg eID card and required for CCSS (Centre commun de la sécurité sociale) health-insurance registration, tax, and social-security records.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Numéro d'identification national](https://ccss.public.lu/fr/glossaire/numero-identification-national/matricule-national.html)
- Lily Design System `luxembourg-matricule-input` and `luxembourg-matricule-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`luxembourg-matricule`](https://github.com/publicprojects-io/luxembourg-matricule/tree/main/implementations/rust).
