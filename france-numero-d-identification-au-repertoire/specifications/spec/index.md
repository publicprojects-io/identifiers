---
title: "Specification: French Social Security Number (NIR) (France)"
identifier: france-numero-d-identification-au-repertoire
version: 0.1.1
status: accepted
---

# Specification: French Social Security Number (NIR) (France)

| | |
|---|---|
| Identifier | French Social Security Number (NIR) — Numéro d'Identification au Répertoire (NIR) |
| Country | France, ISO 3166 code `FR` |
| Slug | `france-numero-d-identification-au-repertoire` |
| Version | 0.1.1 |
| Status | accepted |
| Reference implementation | [`france-numero-d-identification-au-repertoire`](https://github.com/publicprojects-io/france-numero-d-identification-au-repertoire/tree/main/implementations/rust) (Rust) |

This specification is the contract for every implementation of this identifier's validator, in
every language. Where an implementation, its documentation or its tests disagree with it, this
specification wins: fix the implementation, or change the specification on purpose following
the [change workflow](change-workflow.md) and bring every implementation into line.

## Summary

Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune, order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo 97, with 2A read as 19 and 2B as 18.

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
