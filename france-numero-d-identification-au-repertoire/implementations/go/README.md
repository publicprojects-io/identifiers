# france-numero-d-identification-au-repertoire-with-go

Validate the **French Social Security Number (NIR)** of **France** — Numéro d'Identification au Répertoire (NIR) (France) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`france-numero-d-identification-au-repertoire`](https://github.com/publicprojects-io/france-numero-d-identification-au-repertoire/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female), year and month of birth, INSEE département and commune of birth, and a serial number; commonly called the French social security number.

**Where to find it:** Carte Vitale health insurance card, payslips, tax forms, the Ameli health portal, France Connect, and pension correspondence.

| | |
|---|---|
| Country | France, ISO 3166 code `FR` |
| Identifier | French Social Security Number (NIR) |
| Native name | Numéro d'Identification au Répertoire (NIR) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/france-numero-d-identification-au-repertoire/implementations/go
```

The module needs Go 1.22 or later. Import it as `france_numero_d_identification_au_repertoire "github.com/publicprojects-io/france-numero-d-identification-au-repertoire/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
france_numero_d_identification_au_repertoire.Validate("2 55 08 14 168 025 38") // nil
france_numero_d_identification_au_repertoire.IsValid("2 55 08 14 168 025 38") // true

// A malformed value fails with the rule it broke.
errors.Is(france_numero_d_identification_au_repertoire.Validate("§ 55 08 14 168 025 38"), france_numero_d_identification_au_repertoire.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	france_numero_d_identification_au_repertoire "github.com/publicprojects-io/france-numero-d-identification-au-repertoire/implementations/go"
)

func main() {
	typed := "2 55 08 14 168 025 38"
	if err := france_numero_d_identification_au_repertoire.Validate(typed); err == nil {
		// Accept the value.
		fmt.Println("accepted")
	}
	// Output:
	// accepted
}
```

### 2. Tell the user what is wrong

```go
package main

import (
	"errors"
	"fmt"

	france_numero_d_identification_au_repertoire "github.com/publicprojects-io/france-numero-d-identification-au-repertoire/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, france_numero_d_identification_au_repertoire.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, france_numero_d_identification_au_repertoire.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, france_numero_d_identification_au_repertoire.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, france_numero_d_identification_au_repertoire.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, france_numero_d_identification_au_repertoire.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(france_numero_d_identification_au_repertoire.Validate("§ 55 08 14 168 025 38")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	france_numero_d_identification_au_repertoire "github.com/publicprojects-io/france-numero-d-identification-au-repertoire/implementations/go"
)

func main() {
	id, err := france_numero_d_identification_au_repertoire.Parse("2 55 08 14 168 025 38")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 255081416802538
	// stored 15 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	france_numero_d_identification_au_repertoire "github.com/publicprojects-io/france-numero-d-identification-au-repertoire/implementations/go"
)

func main() {
	fmt.Println(france_numero_d_identification_au_repertoire.Compact("2 55 08 14 168 025 38"))
	// Output:
	// 255081416802538
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	france_numero_d_identification_au_repertoire "github.com/publicprojects-io/france-numero-d-identification-au-repertoire/implementations/go"
)

func main() {
	inputs := []string{"2 55 08 14 168 025 38", "§ 55 08 14 168 025 38", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if france_numero_d_identification_au_repertoire.IsValid(value) {
			accepted = append(accepted, value)
		} else {
			problems++
		}
	}
	fmt.Println(len(accepted), problems)
	// Output:
	// 1 2
}
```

### 6. Catch an invalid value

```go
package main

import (
	"errors"
	"fmt"

	france_numero_d_identification_au_repertoire "github.com/publicprojects-io/france-numero-d-identification-au-repertoire/implementations/go"
)

func main() {
	_, err := france_numero_d_identification_au_repertoire.Parse("§ 55 08 14 168 025 38")
	var kind france_numero_d_identification_au_repertoire.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == france_numero_d_identification_au_repertoire.Characters)
	fmt.Println(err)
	// Output:
	// true true
	// characters that cannot appear in this identifier
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `2 55 08 14 168 025 38` | `nil` |
| `185072C12345600` | `france_numero_d_identification_au_repertoire.Characters` |
| `1850775123456` | `france_numero_d_identification_au_repertoire.Length` |
| `1850775123456x1` | `france_numero_d_identification_au_repertoire.Characters` |
| `A55081416802538` | `france_numero_d_identification_au_repertoire.Structure` |
| `055081416802538` | `france_numero_d_identification_au_repertoire.Checksum` |
| `§ 55 08 14 168 025 38` | `france_numero_d_identification_au_repertoire.Characters` |

## Format

15 characters (usually grouped as 1 2 2 2 3 3 2): a 13-character body (sex, birth year and month, department — 2A or 2B for Corsica — commune, and order) followed by a 2-digit Modulus-97 check key.

## Validation rules

Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune, order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo 97, with 2A read as 19 and 2B as 18.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `185072C12345600` |
| `Length` | too few or too many characters once separators are removed | `1850775123456` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `A55081416802538` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `055081416802538` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `FranceNumeroDIdentificationAuRepertoire` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
| `ErrorKind` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`; implements `error`, so `errors.Is` and `errors.As` work. |

Every exported function is total over strings: none panics. Full documentation is in the Go doc comments (`go doc`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Go doc comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** `go vet` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `france-numero-d-identification-au-repertoire` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. The check digit is verified.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
go test ./...   # unit tests, worked examples and the README examples
go vet ./...
```

## References

- [Numéro de sécurité sociale en France](https://fr.wikipedia.org/wiki/Num%C3%A9ro_de_s%C3%A9curit%C3%A9_sociale_en_France)
- [Specification](spec/index.md)
- Lily Design System `france-numero-d-identification-au-repertoire-input` and `france-numero-d-identification-au-repertoire-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
