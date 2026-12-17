---
title: "Identifier: Swiss Social Security Number (AHV/AVS Number) (Switzerland)"
identifier: schweiz-ahv-nummer
version: 0.1.1
status: accepted
---

# Identifier: Swiss Social Security Number (AHV/AVS Number) (Switzerland)

| | |
|---|---|
| Country | Switzerland |
| Country (native) | Schweiz / Suisse / Svizzera |
| ISO 3166 code | `CH` |
| Identifier | Swiss Social Security Number (AHV/AVS Number) |
| Native name | AHV-Nummer / Numéro AVS |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Checksum` |

## Description

Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV card number on 1 July 2008. Used as the key for Switzerland's mandatory universal health-insurance (Krankenversicherung/assurance-maladie) enrolment as well as pensions.

## Where it is found

Printed on the Swiss health-insurance card (carte d'assuré / Versichertenkarte), the AHV/AVS card, and payslips.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Data codes for Switzerland#Social security number](https://en.wikipedia.org/wiki/Data_codes_for_Switzerland)
- Lily Design System `schweiz-ahv-nummer-input` and `schweiz-ahv-nummer-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`schweiz-ahv-nummer`](https://github.com/publicprojects-io/schweiz-ahv-nummer/tree/main/implementations/rust).
