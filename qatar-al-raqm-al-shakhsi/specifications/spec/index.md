---
title: "Specification: Qatar ID Number (QID) (Qatar)"
identifier: qatar-al-raqm-al-shakhsi
version: 0.1.0
status: accepted
---

# Specification: Qatar ID Number (QID) (Qatar)

| | |
|---|---|
| Identifier | Qatar ID Number (QID) — الرقم الشخصي (al-Raqm al-Shakhṣī) |
| Country | Qatar (قطر (Qaṭar)), ISO 3166 code `QA` |
| Slug | `qatar-al-raqm-al-shakhsi` |
| Version | 0.1.0 |
| Status | accepted |
| Reference implementation | [`qatar-al-raqm-al-shakhsi`](https://github.com/publicprojects-io/qatar-al-raqm-al-shakhsi/tree/main/implementations/rust) (Rust) |

This specification is the contract for every implementation of this identifier's validator, in
every language. Where an implementation, its documentation or its tests disagree with it, this
specification wins: fix the implementation, or change the specification on purpose following
the [change workflow](change-workflow.md) and bring every implementation into line.

## Summary

Eleven digits, the Qatar ID (QID) personal number: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.

An implementation provides `compact(value)`, which removes separators, and `validate(value)`,
which applies the rules to the compact form and reports the first rule broken as one of five
error kinds. Nothing is repaired. A valid value is well formed; it is not proof that the
identifier was issued.

## Documents

Read them in this order:

| Document | Purpose |
|---|---|
| [Identifier](identifier.md) | Country, ISO code, native name, description, where it is found, references. |
| [Format](format.md) | The written format and the normalization (compact) rule. |
| [Requirements](requirements.md) | Numbered, testable requirements in RFC 2119 language. |
| [Algorithm](algorithm.md) | The validation algorithm, step by step, in language-neutral pseudocode. |
| [Test vectors](test-vectors.md) | Every worked example and every compact example. |
| [Traceability](traceability.md) | Each requirement mapped to the vectors that test it. |
| [Glossary](glossary.md) | Terms used in this specification. |
| [Decisions](decisions.md) | Design decisions, in ADR style. |
| [Change workflow](change-workflow.md) | How to change this specification and its implementations together. |

The vectors are also in [test-vectors.json](../test-vectors.json).

## Conformance

An implementation conforms to this specification when:

1. it satisfies every MUST and MUST NOT in [requirements.md](requirements.md);
2. it gives the expected result and compact form for every vector in
   [test-vectors.md](test-vectors.md) and `test-vectors.json`;
3. for every other input, it gives the result of the algorithm in [algorithm.md](algorithm.md).

The key words MUST, MUST NOT, SHOULD, SHOULD NOT and MAY are to be read as described in
RFC 2119 and RFC 8174 when, and only when, they appear in capitals.
