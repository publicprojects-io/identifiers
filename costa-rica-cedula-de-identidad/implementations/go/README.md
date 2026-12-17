# costa-rica-cedula-de-identidad-with-go

Validate the **Identity Card Number** of **Costa Rica** — Cédula de Identidad (Cédula de Persona Física) (Costa Rica) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`costa-rica-cedula-de-identidad`](https://github.com/publicprojects-io/costa-rica-cedula-de-identidad/tree/main/implementations/rust): same rules, same results.

## Introduction

A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading zeroes padded. It has no check digit, so only the parts and their lengths can be checked.

**Where to find it:** Printed on the cédula issued by the Tribunal Supremo de Elecciones, and used for tax, banking and health services.

| | |
|---|---|
| Country | Costa Rica, ISO 3166 code `CR` |
| Identifier | Identity Card Number |
| Native name | Cédula de Identidad (Cédula de Persona Física) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/costa-rica-cedula-de-identidad/implementations/go
```

The module needs Go 1.22 or later. Import it as `costa_rica_cedula_de_identidad "github.com/publicprojects-io/costa-rica-cedula-de-identidad/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
costa_rica_cedula_de_identidad.Validate("1-0613-0584") // nil
costa_rica_cedula_de_identidad.IsValid("1-0613-0584") // true

// A malformed value fails with the rule it broke.
errors.Is(costa_rica_cedula_de_identidad.Validate("§-0613-0584"), costa_rica_cedula_de_identidad.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	costa_rica_cedula_de_identidad "github.com/publicprojects-io/costa-rica-cedula-de-identidad/implementations/go"
)

func main() {
	typed := "1-0613-0584"
	if err := costa_rica_cedula_de_identidad.Validate(typed); err == nil {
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

	costa_rica_cedula_de_identidad "github.com/publicprojects-io/costa-rica-cedula-de-identidad/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, costa_rica_cedula_de_identidad.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, costa_rica_cedula_de_identidad.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, costa_rica_cedula_de_identidad.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, costa_rica_cedula_de_identidad.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, costa_rica_cedula_de_identidad.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(costa_rica_cedula_de_identidad.Validate("§-0613-0584")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	costa_rica_cedula_de_identidad "github.com/publicprojects-io/costa-rica-cedula-de-identidad/implementations/go"
)

func main() {
	id, err := costa_rica_cedula_de_identidad.Parse("1-0613-0584")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 106130584
	// stored 9 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	costa_rica_cedula_de_identidad "github.com/publicprojects-io/costa-rica-cedula-de-identidad/implementations/go"
)

func main() {
	fmt.Println(costa_rica_cedula_de_identidad.Compact("1-0613-0584"))
	// Output:
	// 106130584
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	costa_rica_cedula_de_identidad "github.com/publicprojects-io/costa-rica-cedula-de-identidad/implementations/go"
)

func main() {
	inputs := []string{"1-0613-0584", "§-0613-0584", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if costa_rica_cedula_de_identidad.IsValid(value) {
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

	costa_rica_cedula_de_identidad "github.com/publicprojects-io/costa-rica-cedula-de-identidad/implementations/go"
)

func main() {
	_, err := costa_rica_cedula_de_identidad.Parse("§-0613-0584")
	var kind costa_rica_cedula_de_identidad.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == costa_rica_cedula_de_identidad.Characters)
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
| `1-0613-0584` | `nil` |
| `1-613-584` | `nil` |
| `0106130584` | `nil` |
| `0006130584` | `costa_rica_cedula_de_identidad.Structure` |
| `10613058` | `costa_rica_cedula_de_identidad.Length` |
| `§-0613-0584` | `costa_rica_cedula_de_identidad.Characters` |

## Format

A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading zeroes padded. It has no check digit, so only the parts and their lengths can be checked.

## Validation rules

A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each. Written with dashes, each part is checked; written as one number, nine digits (or ten with a leading zero) are required. There is no check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§-0613-0584` |
| `Length` | too few or too many characters once separators are removed | `10613058` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0006130584` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `CostaRicaCedulaDeIdentidad` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `costa-rica-cedula-de-identidad` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. This scheme publishes no check-digit algorithm, so format rules are all that can be checked.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
go test ./...   # unit tests, worked examples and the README examples
go vet ./...
```

## References

- [Cédula de identidad (Costa Rica)](https://es.wikipedia.org/wiki/C%C3%A9dula_de_identidad_(Costa_Rica))
- [Specification](spec/index.md)
- Lily Design System `costa-rica-cedula-de-identidad-input` and `costa-rica-cedula-de-identidad-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
