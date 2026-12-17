---
title: "Identifier: Tax Identification Number (NIF) (Portugal)"
identifier: portugal-numero-de-identificacao-fiscal
version: 0.1.1
status: accepted
---

# Identifier: Tax Identification Number (NIF) (Portugal)

| | |
|---|---|
| Country | Portugal |
| Country (native) | Portugal |
| ISO 3166 code | `PT` |
| Identifier | Tax Identification Number (NIF) |
| Native name | Número de Identificação Fiscal (NIF) |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

## Description

Nine digits, the first eight sequential and the ninth a check digit. The leading digit encodes the entity type: 1–3 individuals; 45 non-residents earning Portuguese income subject to withholding; 5 resident legal entities; 6 public administration; 70/74/75 indivisible estates; 71 non-resident entities subject to definitive withholding; 72 investment funds; 77 NIFs allocated by the tax authority; 78 non-residents in the VAT refund scheme; 79 special cases; 8 sole traders (legacy); 90/91 condominiums, irregular societies, undivided inheritances; 98 non-residents without permanent establishment; 99 civil societies without legal personality.

## Where it is found

Portuguese Cartão de Cidadão (which carries the NIF alongside the civil identification number), tax invoices, employer/contract documents, and the Portal das Finanças.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Personal identification number (Portugal)](https://en.wikipedia.org/wiki/Personal_identification_number_(Portugal))
- Lily Design System `portugal-numero-de-identificacao-fiscal-input` and `portugal-numero-de-identificacao-fiscal-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`portugal-numero-de-identificacao-fiscal`](https://github.com/publicprojects-io/portugal-numero-de-identificacao-fiscal/tree/main/implementations/rust).
