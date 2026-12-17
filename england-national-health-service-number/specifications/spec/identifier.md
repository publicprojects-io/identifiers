---
title: "Identifier: National Health Service (NHS) Number (England)"
identifier: england-national-health-service-number
version: 0.1.1
status: accepted
---

# Identifier: National Health Service (NHS) Number (England)

| | |
|---|---|
| Country | England |
| Country (native) | England |
| ISO 3166 code | `GB-ENG` |
| Identifier | National Health Service (NHS) Number |
| Native name | National Health Service (NHS) Number |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

## Description

Ten-digit number in 3-3-4 format with a Modulus-11 check digit, allocated through the Personal Demographics Service and used as the key patient identifier across the English NHS.

## Where it is found

NHS medical card, GP correspondence, prescriptions, hospital letters, the NHS App and NHS login, and online services such as patient.nhs.uk.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [NHS number](https://en.wikipedia.org/wiki/NHS_number)
- Lily Design System `england-national-health-service-number-input` and `england-national-health-service-number-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`england-national-health-service-number`](https://github.com/publicprojects-io/england-national-health-service-number/tree/main/implementations/rust).
