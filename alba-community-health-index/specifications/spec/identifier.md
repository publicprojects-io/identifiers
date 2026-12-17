---
title: "Identifier: Community Health Index (CHI) Number (Scotland)"
identifier: alba-community-health-index
version: 0.1.0
status: accepted
---

# Identifier: Community Health Index (CHI) Number (Scotland)

| | |
|---|---|
| Country | Scotland |
| Country (native) | Alba |
| ISO 3166 code | `GB-SCT` |
| Identifier | Community Health Index (CHI) Number |
| Native name | Community Health Index (CHI) Number |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Date`, `Checksum` |

## Description

Ten-digit number identifying every patient registered with NHS Scotland; encodes the date of birth (DDMMYY), two random digits, a sex digit (odd male, even female), and a Modulus-11 check digit.

## Where it is found

Printed on the NHS Scotland medical card, prescriptions, GP correspondence, hospital appointment letters, and the NHS Inform patient portal.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [National Health Service Central Register](https://en.wikipedia.org/wiki/National_Health_Service_Central_Register)
- Lily Design System `alba-community-health-index-input` and `alba-community-health-index-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`alba-community-health-index`](https://github.com/publicprojects-io/alba-community-health-index/tree/main/implementations/rust).
