---
title: "Identifier: Individual Identification Number (IIN) (Kazakhstan)"
identifier: qazaqstan-zheke-saikestendiru-nomiri
version: 0.1.1
status: accepted
---

# Identifier: Individual Identification Number (IIN) (Kazakhstan)

| | |
|---|---|
| Country | Kazakhstan |
| Country (native) | Қазақстан (Qazaqstan) |
| ISO 3166 code | `KZ` |
| Identifier | Individual Identification Number (IIN) |
| Native name | Жеке сәйкестендіру нөмірі, ЖСН (Jeke säikestendıru nömırı) |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date`, `Checksum` |

## Description

Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11, modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is 10 again the number is not issued.

## Where it is found

Printed on the identity card and passport, and used as the personal tax number and in every eGov service.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [OECD: Kazakhstan TIN](https://www.oecd.org/tax/automatic-exchange/crs-implementation-and-assistance/tax-identification-numbers/Kazakhstan-TIN.pdf)
- Lily Design System `qazaqstan-zheke-saikestendiru-nomiri-input` and `qazaqstan-zheke-saikestendiru-nomiri-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`qazaqstan-zheke-saikestendiru-nomiri`](https://github.com/publicprojects-io/qazaqstan-zheke-saikestendiru-nomiri/tree/main/implementations/rust).
