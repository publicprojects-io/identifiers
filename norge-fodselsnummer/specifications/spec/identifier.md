---
title: "Identifier: Birth Number / 11-digit Personal ID (Norway)"
identifier: norge-fodselsnummer
version: 0.1.1
status: accepted
---

# Identifier: Birth Number / 11-digit Personal ID (Norway)

| | |
|---|---|
| Country | Norway |
| Country (native) | Norge |
| ISO 3166 code | `NO` |
| Identifier | Birth Number / 11-digit Personal ID |
| Native name | Fødselsnummer |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Date`, `Checksum` |

## Description

Eleven digits where the first six are the date of birth (DDMMYY) and the next three are a personal/serial number — odd for males, even for females. The final two digits are check digits computed using a weighted Modulus-11.

## Where it is found

Norwegian passport, national ID card, driving licence, bank cards, payslips, and the Altinn government portal.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [National identification number — Norway](https://en.wikipedia.org/wiki/National_identification_number#Norway)
- Lily Design System `norge-fodselsnummer-input` and `norge-fodselsnummer-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`norge-fodselsnummer`](https://github.com/publicprojects-io/norge-fodselsnummer/tree/main/implementations/rust).
