---
title: "Identifier: Permanent Account Number (PAN) (India)"
identifier: bharat-permanent-account-number
version: 0.1.1
status: accepted
---

# Identifier: Permanent Account Number (PAN) (India)

| | |
|---|---|
| Country | India |
| Country (native) | भारत (Bhārat) |
| ISO 3166 code | `IN` |
| Identifier | Permanent Account Number (PAN) |
| Native name | Permanent Account Number (PAN) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure` |

## Description

Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter for the holder's status (P for an individual), the first letter of the surname or name, a four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.

## Where it is found

Printed on the PAN card and e-PAN, and on tax returns, Form 16 and TDS certificates, bank account opening forms and invoices.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Permanent account number](https://en.wikipedia.org/wiki/Permanent_account_number)
- Lily Design System `bharat-permanent-account-number-input` and `bharat-permanent-account-number-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`bharat-permanent-account-number`](https://github.com/publicprojects-io/bharat-permanent-account-number/tree/main/implementations/rust).
