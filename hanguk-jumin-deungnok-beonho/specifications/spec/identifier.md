---
title: "Identifier: Resident Registration Number (RRN) (South Korea)"
identifier: hanguk-jumin-deungnok-beonho
version: 0.1.1
status: accepted
---

# Identifier: Resident Registration Number (RRN) (South Korea)

| | |
|---|---|
| Country | South Korea |
| Country (native) | 한국 (Hanguk) |
| ISO 3166 code | `KR` |
| Identifier | Resident Registration Number (RRN) |
| Native name | 주민등록번호 (Jumin Deungnok Beonho) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Date` |

## Description

Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD); the seventh digit encodes sex and birth century; digits eight through eleven encode place of registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over the preceding twelve. Every resident is enrolled in National Health Insurance (NHIS) against this number.

## Where it is found

Printed on the Resident Registration Card (주민등록증) and required for enrolling in National Health Insurance, banking, and most administrative services.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Resident registration number](https://en.wikipedia.org/wiki/Resident_registration_number)
- Lily Design System `hanguk-jumin-deungnok-beonho-input` and `hanguk-jumin-deungnok-beonho-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`hanguk-jumin-deungnok-beonho`](https://github.com/publicprojects-io/hanguk-jumin-deungnok-beonho/tree/main/implementations/rust).
