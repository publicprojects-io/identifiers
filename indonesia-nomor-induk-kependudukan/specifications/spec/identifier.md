---
title: "Identifier: Population Identification Number (NIK) (Indonesia)"
identifier: indonesia-nomor-induk-kependudukan
version: 0.1.0
status: accepted
---

# Identifier: Population Identification Number (NIK) (Indonesia)

| | |
|---|---|
| Country | Indonesia |
| Country (native) | Indonesia |
| ISO 3166 code | `ID` |
| Identifier | Population Identification Number (NIK) |
| Native name | Nomor Induk Kependudukan (NIK) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date` |

## Description

Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province, regency/city, and sub-district of first registration; the next six encode date of birth (with 40 added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published check digit.

## Where it is found

Printed on the Kartu Tanda Penduduk (KTP) national ID card, and required to enrol in BPJS Kesehatan, Indonesia's national government health-insurance body.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Nomor Induk Kependudukan](https://en.wikipedia.org/wiki/National_identification_number#Indonesia)
- Lily Design System `indonesia-nomor-induk-kependudukan-input` and `indonesia-nomor-induk-kependudukan-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`indonesia-nomor-induk-kependudukan`](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan/tree/main/implementations/rust).
