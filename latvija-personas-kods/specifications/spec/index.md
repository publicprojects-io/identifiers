---
title: "Specification: Personal Code (Latvia)"
identifier: latvija-personas-kods
version: 0.1.0
status: accepted
---

# Specification: Personal Code (Latvia)

| | |
|---|---|
| Identifier | Personal Code — Personas kods |
| Country | Latvia (Latvija), ISO 3166 code `LV` |
| Slug | `latvija-personas-kods` |
| Version | 0.1.0 |
| Status | accepted |
| Reference implementation | [`latvija-personas-kods`](https://github.com/publicprojects-io/latvija-personas-kods/tree/main/implementations/rust) (Rust) |

This specification is the contract for every implementation of this identifier's validator, in
every language. Where an implementation, its documentation or its tests disagree with it, this
specification wins: fix the implementation, or change the specification on purpose following
the [change workflow](change-workflow.md) and bring every implementation into line.

## Summary

Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An older code is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a serial, and a check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the first ten digits) modulo 11 modulo 10.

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
