---
title: "Identifier: PhilHealth Identification Number (PIN) (Philippines)"
identifier: pilipinas-philhealth-identification-number
version: 0.1.0
status: accepted
---

# Identifier: PhilHealth Identification Number (PIN) (Philippines)

| | |
|---|---|
| Country | Philippines |
| Country (native) | Pilipinas |
| ISO 3166 code | `PH` |
| Identifier | PhilHealth Identification Number (PIN) |
| Native name | PhilHealth Identification Number (PIN) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length` |

## Description

Twelve-digit number assigned by the Philippine Health Insurance Corporation (PhilHealth) to every enrolled member, commonly displayed grouped as NN-NNNNNNNNN-N. No published check-digit algorithm; correctness is confirmed against PhilHealth's own membership records.

## Where it is found

Printed on the PhilHealth Member Data Record (MDR) and ID card, and shown in the PhilHealth mobile app and online member portal.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [PhilHealth](https://en.wikipedia.org/wiki/PhilHealth)
- Lily Design System `pilipinas-philhealth-identification-number-input` and `pilipinas-philhealth-identification-number-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`pilipinas-philhealth-identification-number`](https://github.com/publicprojects-io/pilipinas-philhealth-identification-number/tree/main/implementations/rust).
