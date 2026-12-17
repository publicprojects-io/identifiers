---
title: "Identifier: National Identification Number (Thailand)"
identifier: prathet-thai-lek-prajam-tua-prachachon
version: 0.1.1
status: accepted
---

# Identifier: National Identification Number (Thailand)

| | |
|---|---|
| Country | Thailand |
| Country (native) | ประเทศไทย (Prathet Thai) |
| ISO 3166 code | `TH` |
| Identifier | National Identification Number |
| Native name | เลขประจำตัวประชาชน (Lek Prajam Tua Prachachon) |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

## Description

Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number; digit 13 is a Modulus-11 check digit computed over the first twelve digits.

## Where it is found

Printed on the Thai National ID Card (บัตรประจำตัวประชาชน) and required to register for the Universal Coverage Scheme (the "Gold Card"), Thailand's national health-insurance system.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Thai identity card](https://en.wikipedia.org/wiki/Thai_identity_card)
- Lily Design System `prathet-thai-lek-prajam-tua-prachachon-input` and `prathet-thai-lek-prajam-tua-prachachon-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`prathet-thai-lek-prajam-tua-prachachon`](https://github.com/publicprojects-io/prathet-thai-lek-prajam-tua-prachachon/tree/main/implementations/rust).
