---
title: "Identifier: Social Security Number (SSN) (United States)"
identifier: united-states-social-security-number
version: 0.1.0
status: accepted
---

# Identifier: Social Security Number (SSN) (United States)

| | |
|---|---|
| Country | United States |
| Country (native) | United States |
| ISO 3166 code | `US` |
| Identifier | Social Security Number (SSN) |
| Native name | Social Security Number (SSN) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

## Description

Nine-digit number in XXX-XX-XXXX format issued by the Social Security Administration since 1936 to track workers' earnings; randomised since 2011. Now a de facto national identifier in the United States.

## Where it is found

Social Security card, W-2 forms, tax returns (IRS Form 1040), payslips, and the SSA "my Social Security" portal.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Social Security number](https://en.wikipedia.org/wiki/Social_Security_number)
- Lily Design System `united-states-social-security-number-input` and `united-states-social-security-number-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`united-states-social-security-number`](https://github.com/publicprojects-io/united-states-social-security-number/tree/main/implementations/rust).
