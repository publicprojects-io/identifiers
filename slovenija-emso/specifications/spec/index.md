---
title: "Specification: Unique Master Citizen Number (EMŠO) (Slovenia)"
identifier: slovenija-emso
version: 0.1.1
status: accepted
---

# Specification: Unique Master Citizen Number (EMŠO) (Slovenia)

| | |
|---|---|
| Identifier | Unique Master Citizen Number (EMŠO) — Enotna Matična Številka Občana (EMŠO) |
| Country | Slovenia (Slovenija), ISO 3166 code `SI` |
| Slug | `slovenija-emso` |
| Version | 0.1.1 |
| Status | accepted |
| Reference implementation | [`slovenija-emso`](https://github.com/publicprojects-io/slovenija-emso/tree/main/implementations/rust) (Rust) |

This specification is the contract for every implementation of this identifier's validator, in
every language. Where an implementation, its documentation or its tests disagree with it, this
specification wins: fix the implementation, or change the specification on purpose following
the [change workflow](change-workflow.md) and bring every implementation into line.

## Summary

Thirteen digits: DDMMYYY (a three-digit year, 2000 to 2099 below 100 and 1000 to 1999 above), a two-digit region, a serial, and a check from weights 7 6 5 4 3 2 7 6 5 4 3 2 modulo 11 (11 minus the remainder; 11 gives 0, and 10 is never issued).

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
