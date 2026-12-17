---
title: "Identifier: Individual Health Identifier (IHI) (Eire)"
identifier: eire-individual-health-identifier
version: 0.1.1
status: accepted
---

# Identifier: Individual Health Identifier (IHI) (Eire)

| | |
|---|---|
| Country | Eire |
| Country (native) | Éire / Eire |
| ISO 3166 code | `IE` |
| Identifier | Individual Health Identifier (IHI) |
| Native name | Individual Health Identifier (IHI) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length` |

## Description

Ten-digit lifelong identifier created under the 2014 Health Identifiers Act and operated by the Health Service Executive (HSE) to uniquely identify every person using a health or social care service in Eire.

## Where it is found

HSE correspondence, hospital and GP appointment letters, the National Shared Care Record, and patient-facing portals.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Healthcare in Republic of Eire](https://en.wikipedia.org/wiki/Healthcare_in_Republic_of_Ireland)
- Lily Design System `eire-individual-health-identifier-input` and `eire-individual-health-identifier-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`eire-individual-health-identifier`](https://github.com/publicprojects-io/eire-individual-health-identifier/tree/main/implementations/rust).
