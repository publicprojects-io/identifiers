---
title: "Identifier: Italian Fiscal Code (CF) (Italy)"
identifier: italia-codice-fiscale
version: 0.1.0
status: accepted
---

# Identifier: Italian Fiscal Code (CF) (Italy)

| | |
|---|---|
| Country | Italy |
| Country (native) | Italia |
| ISO 3166 code | `IT` |
| Identifier | Italian Fiscal Code (CF) |
| Native name | Codice Fiscale (CF) |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Structure`, `Date`, `Checksum` |

## Description

Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3 letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40 for women), place of birth (4-character Belfiore code), and a final check letter. Example: RSSMRA62B25E205I.

## Where it is found

Codice Fiscale paper card or Tessera Sanitaria (national health-service card), which carries the fiscal code on a magnetic stripe.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Italian fiscal code](https://en.wikipedia.org/wiki/Italian_fiscal_code)
- Lily Design System `italia-codice-fiscale-input` and `italia-codice-fiscale-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`italia-codice-fiscale`](https://github.com/publicprojects-io/italia-codice-fiscale/tree/main/implementations/rust).
