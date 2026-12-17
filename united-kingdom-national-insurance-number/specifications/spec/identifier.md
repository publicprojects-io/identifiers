---
title: "Identifier: National Insurance Number (NINO) (United Kingdom)"
identifier: united-kingdom-national-insurance-number
version: 0.1.0
status: accepted
---

# Identifier: National Insurance Number (NINO) (United Kingdom)

| | |
|---|---|
| Country | United Kingdom |
| Country (native) | United Kingdom |
| ISO 3166 code | `GB` |
| Identifier | National Insurance Number (NINO) |
| Native name | National Insurance Number (NINO) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

## Description

Two prefix letters, six digits, and one suffix letter (always A, B, C, or D). Example: AB123456A. The letters D, F, I, Q, U, and V are not used as either of the first two letters of the prefix; O is not used as the second letter. Administrative prefixes used internally by HMRC and DWP (OO, CR, FY, MW, NC, PP, PZ, TN) are not valid NINOs.

## Where it is found

Plastic National Insurance card (legacy), letters from HMRC or DWP, payslips, form P60, tax returns, and the HMRC personal tax account.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [National Insurance number](https://en.wikipedia.org/wiki/National_Insurance_number)
- Lily Design System `united-kingdom-national-insurance-number-input` and `united-kingdom-national-insurance-number-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`united-kingdom-national-insurance-number`](https://github.com/publicprojects-io/united-kingdom-national-insurance-number/tree/main/implementations/rust).
