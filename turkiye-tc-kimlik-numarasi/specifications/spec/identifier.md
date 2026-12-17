---
title: "Identifier: Turkish Republic Identity Number (Turkey)"
identifier: turkiye-tc-kimlik-numarasi
version: 0.1.0
status: accepted
---

# Identifier: Turkish Republic Identity Number (Turkey)

| | |
|---|---|
| Country | Turkey |
| Country (native) | Türkiye |
| ISO 3166 code | `TR` |
| Identifier | Turkish Republic Identity Number |
| Native name | T.C. Kimlik Numarası |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Checksum` |

## Description

Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the sum of the first ten digits. The eleventh digit is always even.

## Where it is found

Printed on the Turkish national identity card (T.C. Kimlik Kartı) and required to register with SGK (Sosyal Güvenlik Kurumu), Turkey's Social Security Institution, for health coverage.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Turkish Identification Number](https://en.wikipedia.org/wiki/Turkish_Identification_Number)
- Lily Design System `turkiye-tc-kimlik-numarasi-input` and `turkiye-tc-kimlik-numarasi-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`turkiye-tc-kimlik-numarasi`](https://github.com/publicprojects-io/turkiye-tc-kimlik-numarasi/tree/main/implementations/rust).
