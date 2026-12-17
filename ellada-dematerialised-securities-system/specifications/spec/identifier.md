---
title: "Identifier: Dematerialised Securities System (DSS) Investor Share Code (Greece)"
identifier: ellada-dematerialised-securities-system
version: 0.1.0
status: accepted
---

# Identifier: Dematerialised Securities System (DSS) Investor Share Code (Greece)

| | |
|---|---|
| Country | Greece |
| Country (native) | Ελλάδα |
| ISO 3166 code | `GR` |
| Identifier | Dematerialised Securities System (DSS) Investor Share Code |
| Native name | Σύστημα Άυλων Τίτλων (ΣΑΤ) |
| Check digit | none published; format rules only |
| Error kinds reported | `Characters`, `Length` |

## Description

Ten-digit investor identifier linked to personal details (name, identity-card number, passport number, tax registration number); the investor share is the account record held in the DSS operated by the Hellenic Central Securities Depository (ATHEXCSD).

## Where it is found

Account statements and confirmations issued by the Hellenic Central Securities Depository (ATHEXCSD) and by the investor's appointed operator (broker or bank).

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Central Securities Depository](https://en.wikipedia.org/wiki/Central_Securities_Depository)
- Lily Design System `ellada-dematerialised-securities-system-input` and `ellada-dematerialised-securities-system-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`ellada-dematerialised-securities-system`](https://github.com/publicprojects-io/ellada-dematerialised-securities-system/tree/main/implementations/rust).
