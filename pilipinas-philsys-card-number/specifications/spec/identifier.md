---
title: "Identifier: PhilSys Card Number (PCN) (Philippines)"
identifier: pilipinas-philsys-card-number
version: 0.1.1
status: accepted
---

# Identifier: PhilSys Card Number (PCN) (Philippines)

| | |
|---|---|
| Country | Philippines |
| Country (native) | Pilipinas |
| ISO 3166 code | `PH` |
| Identifier | PhilSys Card Number (PCN) |
| Native name | PhilSys Card Number (PCN) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length` |

## Description

Sixteen digits, written NNNN-NNNN-NNNN-NNNN, issued by the Philippine Statistics Authority: the public token of the confidential PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Republic Act 11055 forbids collecting the twelve-digit PSN; use the PCN.

## Where it is found

Printed on the front of the PhilID card and the ePhilID, and encoded in its signed QR code.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Philippine Identification System](https://en.wikipedia.org/wiki/Philippine_Identification_System)
- Lily Design System `pilipinas-philsys-card-number-input` and `pilipinas-philsys-card-number-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`pilipinas-philsys-card-number`](https://github.com/publicprojects-io/pilipinas-philsys-card-number/tree/main/implementations/rust).
