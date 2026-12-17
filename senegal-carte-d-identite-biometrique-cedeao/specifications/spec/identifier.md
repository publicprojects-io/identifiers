---
title: "Identifier: ECOWAS Biometric Identity Card Number (Senegal)"
identifier: senegal-carte-d-identite-biometrique-cedeao
version: 0.1.0
status: accepted
---

# Identifier: ECOWAS Biometric Identity Card Number (Senegal)

| | |
|---|---|
| Country | Senegal |
| Country (native) | Sénégal |
| ISO 3166 code | `SN` |
| Identifier | ECOWAS Biometric Identity Card Number |
| Native name | Numéro de la carte d'identité biométrique CEDEAO |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date` |

## Description

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

## Where it is found

Printed on the front of the Senegalese ECOWAS biometric identity card, which is also the voter card.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `senegal-carte-d-identite-biometrique-cedeao-input` and `senegal-carte-d-identite-biometrique-cedeao-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`senegal-carte-d-identite-biometrique-cedeao`](https://github.com/publicprojects-io/senegal-carte-d-identite-biometrique-cedeao/tree/main/implementations/rust).
