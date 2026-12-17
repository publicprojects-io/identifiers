---
title: "Identifier: Birth Number / Personal Number (Slovakia)"
identifier: slovensko-rodne-cislo
version: 0.1.0
status: accepted
---

# Identifier: Birth Number / Personal Number (Slovakia)

| | |
|---|---|
| Country | Slovakia |
| Country (native) | Slovensko |
| ISO 3166 code | `SK` |
| Identifier | Birth Number / Personal Number |
| Native name | Rodné číslo (RČ) |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date`, `Checksum` |

## Description

Ten-digit code in the form YYMMDDCCCX: the first six digits are the date of birth (with month offset of +50 for women, so MM is 01–12 for men and 51–62 for women), CCC is a serial number distinguishing persons born on the same date, and X is a check digit such that the entire number is divisible by 11.

## Where it is found

Birth certificate (rodný list), national ID card (občiansky preukaz), driving licence, and other personal documents.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [National identification number — Slovakia](https://en.wikipedia.org/wiki/National_identification_number#Slovakia)
- Lily Design System `slovensko-rodne-cislo-input` and `slovensko-rodne-cislo-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`slovensko-rodne-cislo`](https://github.com/publicprojects-io/slovensko-rodne-cislo/tree/main/implementations/rust).
