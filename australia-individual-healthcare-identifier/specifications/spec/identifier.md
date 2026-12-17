---
title: "Identifier: Individual Healthcare Identifier (IHI) (Australia)"
identifier: australia-individual-healthcare-identifier
version: 0.1.1
status: accepted
---

# Identifier: Individual Healthcare Identifier (IHI) (Australia)

| | |
|---|---|
| Country | Australia |
| Country (native) | Australia |
| ISO 3166 code | `AU` |
| Identifier | Individual Healthcare Identifier (IHI) |
| Native name | Individual Healthcare Identifier (IHI) |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Checksum` |

## Description

Unique 16-digit number assigned by the Healthcare Identifiers Service to each person receiving healthcare in Australia, used to link records in My Health Record and other national digital health services.

## Where it is found

Medicare online account, the My Health Record portal, hospital admission paperwork, and clinical correspondence.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [My Health Record](https://en.wikipedia.org/wiki/My_Health_Record)
- Lily Design System `australia-individual-healthcare-identifier-input` and `australia-individual-healthcare-identifier-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`australia-individual-healthcare-identifier`](https://github.com/publicprojects-io/australia-individual-healthcare-identifier/tree/main/implementations/rust).
