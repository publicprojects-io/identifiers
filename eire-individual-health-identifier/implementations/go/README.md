# eire-individual-health-identifier-with-go

Validate the **Individual Health Identifier (IHI)** of **Eire** — Individual Health Identifier (IHI) (Éire / Eire) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`eire-individual-health-identifier`](https://github.com/publicprojects-io/eire-individual-health-identifier/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten-digit lifelong identifier created under the 2014 Health Identifiers Act and operated by the Health Service Executive (HSE) to uniquely identify every person using a health or social care service in Eire.

**Where to find it:** HSE correspondence, hospital and GP appointment letters, the National Shared Care Record, and patient-facing portals.

| | |
|---|---|
| Country | Eire (Éire / Eire), ISO 3166 code `IE` |
| Identifier | Individual Health Identifier (IHI) |
| Native name | Individual Health Identifier (IHI) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/eire-individual-health-identifier/implementations/go
```

The module needs Go 1.22 or later. Import it as `eire_individual_health_identifier "github.com/publicprojects-io/eire-individual-health-identifier/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
eire_individual_health_identifier.Validate("1234567890") // nil
eire_individual_health_identifier.IsValid("1234567890") // true

// A malformed value fails with the rule it broke.
errors.Is(eire_individual_health_identifier.Validate("§234567890"), eire_individual_health_identifier.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	eire_individual_health_identifier "github.com/publicprojects-io/eire-individual-health-identifier/implementations/go"
)

func main() {
	typed := "1234567890"
	if err := eire_individual_health_identifier.Validate(typed); err == nil {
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

	eire_individual_health_identifier "github.com/publicprojects-io/eire-individual-health-identifier/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, eire_individual_health_identifier.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, eire_individual_health_identifier.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, eire_individual_health_identifier.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, eire_individual_health_identifier.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, eire_individual_health_identifier.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(eire_individual_health_identifier.Validate("§234567890")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	eire_individual_health_identifier "github.com/publicprojects-io/eire-individual-health-identifier/implementations/go"
)

func main() {
	id, err := eire_individual_health_identifier.Parse("1234567890")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 1234567890
	// stored 10 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	eire_individual_health_identifier "github.com/publicprojects-io/eire-individual-health-identifier/implementations/go"
)

func main() {
	fmt.Println(eire_individual_health_identifier.Compact("1234567890"))
	// Output:
	// 1234567890
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	eire_individual_health_identifier "github.com/publicprojects-io/eire-individual-health-identifier/implementations/go"
)

func main() {
	inputs := []string{"1234567890", "§234567890", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if eire_individual_health_identifier.IsValid(value) {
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

	eire_individual_health_identifier "github.com/publicprojects-io/eire-individual-health-identifier/implementations/go"
)

func main() {
	_, err := eire_individual_health_identifier.Parse("§234567890")
	var kind eire_individual_health_identifier.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == eire_individual_health_identifier.Characters)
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
| `1234567890` | `nil` |
| `123456789` | `eire_individual_health_identifier.Length` |
| `§234567890` | `eire_individual_health_identifier.Characters` |

## Format

10-digit lifelong identifier issued by the Health Service Executive (HSE); no published check-digit algorithm.

## Validation rules

Ten digits. The Health Service Executive does not publish a check algorithm.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§234567890` |
| `Length` | too few or too many characters once separators are removed | `123456789` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `EireIndividualHealthIdentifier` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `eire-individual-health-identifier` for every input.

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

- [Healthcare in Republic of Eire](https://en.wikipedia.org/wiki/Healthcare_in_Republic_of_Ireland)
- [Specification](spec/index.md)
- Lily Design System `eire-individual-health-identifier-input` and `eire-individual-health-identifier-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
