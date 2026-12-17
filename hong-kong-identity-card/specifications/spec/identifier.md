---
title: "Identifier: Hong Kong Identity Card Number (Hong Kong)"
identifier: hong-kong-identity-card
version: 0.1.0
status: accepted
---

# Identifier: Hong Kong Identity Card Number (Hong Kong)

| | |
|---|---|
| Country | Hong Kong |
| Country (native) | 香港 (Hēunggóng) |
| ISO 3166 code | `HK` |
| Identifier | Hong Kong Identity Card Number |
| Native name | 香港身份證號碼 |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Structure`, `Length`, `Checksum` |

## Description

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

## Where it is found

Printed on the Hong Kong Identity Card, and asked for by hospitals, clinics, banks, employers and government services.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Hong Kong identity card](https://en.wikipedia.org/wiki/Hong_Kong_identity_card)
- Lily Design System `hong-kong-identity-card-input` and `hong-kong-identity-card-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`hong-kong-identity-card`](https://github.com/publicprojects-io/hong-kong-identity-card/tree/main/implementations/rust).
