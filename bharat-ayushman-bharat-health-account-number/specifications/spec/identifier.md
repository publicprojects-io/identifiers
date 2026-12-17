---
title: "Identifier: Ayushman Bharat Health Account (ABHA) Number (India)"
identifier: bharat-ayushman-bharat-health-account-number
version: 0.1.0
status: accepted
---

# Identifier: Ayushman Bharat Health Account (ABHA) Number (India)

| | |
|---|---|
| Country | India |
| Country (native) | भारत (Bhārat) |
| ISO 3166 code | `IN` |
| Identifier | Ayushman Bharat Health Account (ABHA) Number |
| Native name | आयुष्मान भारत स्वास्थ्य खाता संख्या (ABHA Number) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length` |

## Description

Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.

## Where it is found

Shown on the ABHA card downloaded from the ABHA portal or app, and asked for at hospital and clinic registration.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Ayushman Bharat Digital Mission](https://en.wikipedia.org/wiki/Ayushman_Bharat_Digital_Mission)
- Lily Design System `bharat-ayushman-bharat-health-account-number-input` and `bharat-ayushman-bharat-health-account-number-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`bharat-ayushman-bharat-health-account-number`](https://github.com/publicprojects-io/bharat-ayushman-bharat-health-account-number/tree/main/implementations/rust).
