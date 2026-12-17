---
title: "Identifier: National Identification Number (NIN) (Uganda)"
identifier: uganda-national-identification-number
version: 0.1.0
status: accepted
---

# Identifier: National Identification Number (NIN) (Uganda)

| | |
|---|---|
| Country | Uganda |
| Country (native) | Uganda |
| ISO 3166 code | `UG` |
| Identifier | National Identification Number (NIN) |
| Native name | National Identification Number (NIN) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

## Description

Fourteen characters issued by the National Identification and Registration Authority (NIRA): two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

## Where it is found

Printed on the Ugandan national identity card, and asked for to register a SIM card, open a bank account or access public services.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `uganda-national-identification-number-input` and `uganda-national-identification-number-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`uganda-national-identification-number`](https://github.com/publicprojects-io/uganda-national-identification-number/tree/main/implementations/rust).
