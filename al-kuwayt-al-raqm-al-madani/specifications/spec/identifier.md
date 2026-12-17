---
title: "Identifier: Civil ID Number (Kuwait)"
identifier: al-kuwayt-al-raqm-al-madani
version: 0.1.0
status: accepted
---

# Identifier: Civil ID Number (Kuwait)

| | |
|---|---|
| Country | Kuwait |
| Country (native) | الكويت (al-Kuwayt) |
| ISO 3166 code | `KW` |
| Identifier | Civil ID Number |
| Native name | الرقم المدني (al-Raqm al-Madanī) |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date`, `Checksum` |

## Description

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

## Where it is found

Printed on the Kuwaiti Civil ID card for citizens and residents, and shown in the Kuwait Mobile ID and Sahel apps.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `al-kuwayt-al-raqm-al-madani-input` and `al-kuwayt-al-raqm-al-madani-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`al-kuwayt-al-raqm-al-madani`](https://github.com/publicprojects-io/al-kuwayt-al-raqm-al-madani/tree/main/implementations/rust).
