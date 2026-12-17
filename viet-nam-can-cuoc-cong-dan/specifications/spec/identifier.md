---
title: "Identifier: Citizen Identification Number (CCCD) (Viet Nam)"
identifier: viet-nam-can-cuoc-cong-dan
version: 0.1.1
status: accepted
---

# Identifier: Citizen Identification Number (CCCD) (Viet Nam)

| | |
|---|---|
| Country | Viet Nam |
| Country (native) | Việt Nam |
| ISO 3166 code | `VN` |
| Identifier | Citizen Identification Number (CCCD) |
| Native name | Số căn cước công dân (CCCD) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length` |

## Description

Twelve digits: a three-digit code for the province or country of registration, one digit for gender and century of birth (0 male and 1 female for the 1900s, 2 male and 3 female for the 2000s, and so on in pairs), the last two digits of the year of birth, and six random digits. There is no published check digit.

## Where it is found

Printed on the Citizen Identity Card (Căn cước công dân), and used for health insurance, banking, tax and government services.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Vietnamese identity card](https://en.wikipedia.org/wiki/Vietnamese_identity_card)
- Lily Design System `viet-nam-can-cuoc-cong-dan-input` and `viet-nam-can-cuoc-cong-dan-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`viet-nam-can-cuoc-cong-dan`](https://github.com/publicprojects-io/viet-nam-can-cuoc-cong-dan/tree/main/implementations/rust).
