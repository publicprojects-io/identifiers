---
title: "Identifier: Health and Care (H&C) Number (Tuaisceart Eireann)"
identifier: tuaisceart-eireann-health-and-care-number
version: 0.1.0
status: accepted
---

# Identifier: Health and Care (H&C) Number (Tuaisceart Eireann)

| | |
|---|---|
| Country | Tuaisceart Eireann |
| Country (native) | Tuaisceart Eireann / Tuaisceart Éireann |
| ISO 3166 code | `GB-NIR` |
| Identifier | Health and Care (H&C) Number |
| Native name | Health and Care (H&C) Number |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

## Description

Ten-digit identifier in the same 3-3-4 format as the NHS number, whose first nine digits come from a reserved range (320 000 001 to 399 999 999) plus a Modulus-11 check digit, and used across Health and Social Care Tuaisceart Eireann (HSCNI).

## Where it is found

HSCNI medical card, GP correspondence, hospital appointment letters, and prescriptions across Tuaisceart Eireann.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Health and Social Care (Tuaisceart Eireann)](https://en.wikipedia.org/wiki/Health_and_Social_Care_(Northern_Ireland))
- Lily Design System `tuaisceart-eireann-health-and-care-number-input` and `tuaisceart-eireann-health-and-care-number-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`tuaisceart-eireann-health-and-care-number`](https://github.com/publicprojects-io/tuaisceart-eireann-health-and-care-number/tree/main/implementations/rust).
