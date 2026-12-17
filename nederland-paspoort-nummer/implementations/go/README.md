# nederland-paspoort-nummer-with-go

Validate the **National Passport Number** of **Netherlands** — Paspoortnummer (Nederland) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`nederland-paspoort-nummer`](https://github.com/publicprojects-io/nederland-paspoort-nummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine characters: positions 1 and 2 are uppercase letters [A-Z] except O; positions 3–8 are alphanumeric [A-Z][0-9] except O; position 9 is a digit [0-9].

**Where to find it:** Dutch passport (Nederlands paspoort), printed on the data page and in the machine-readable zone.

| | |
|---|---|
| Country | Netherlands (Nederland), ISO 3166 code `NL` |
| Identifier | National Passport Number |
| Native name | Paspoortnummer |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/nederland-paspoort-nummer/implementations/go
```

The module needs Go 1.22 or later. Import it as `nederland_paspoort_nummer "github.com/publicprojects-io/nederland-paspoort-nummer/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
nederland_paspoort_nummer.Validate("SPECI2014") // nil
nederland_paspoort_nummer.IsValid("SPECI2014") // true

// A malformed value fails with the rule it broke.
errors.Is(nederland_paspoort_nummer.Validate("§PECI2014"), nederland_paspoort_nummer.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	nederland_paspoort_nummer "github.com/publicprojects-io/nederland-paspoort-nummer/implementations/go"
)

func main() {
	typed := "SPECI2014"
	if err := nederland_paspoort_nummer.Validate(typed); err == nil {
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

	nederland_paspoort_nummer "github.com/publicprojects-io/nederland-paspoort-nummer/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, nederland_paspoort_nummer.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, nederland_paspoort_nummer.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, nederland_paspoort_nummer.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, nederland_paspoort_nummer.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, nederland_paspoort_nummer.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(nederland_paspoort_nummer.Validate("§PECI2014")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	nederland_paspoort_nummer "github.com/publicprojects-io/nederland-paspoort-nummer/implementations/go"
)

func main() {
	id, err := nederland_paspoort_nummer.Parse("SPECI2014")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// SPECI2014
	// stored 9 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	nederland_paspoort_nummer "github.com/publicprojects-io/nederland-paspoort-nummer/implementations/go"
)

func main() {
	fmt.Println(nederland_paspoort_nummer.Compact("SPECI2014"))
	// Output:
	// SPECI2014
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	nederland_paspoort_nummer "github.com/publicprojects-io/nederland-paspoort-nummer/implementations/go"
)

func main() {
	inputs := []string{"SPECI2014", "§PECI2014", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if nederland_paspoort_nummer.IsValid(value) {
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

	nederland_paspoort_nummer "github.com/publicprojects-io/nederland-paspoort-nummer/implementations/go"
)

func main() {
	_, err := nederland_paspoort_nummer.Parse("§PECI2014")
	var kind nederland_paspoort_nummer.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == nederland_paspoort_nummer.Characters)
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
| `SPECI2014` | `nil` |
| `SPOCI2014` | `nederland_paspoort_nummer.Structure` |
| `S1ECI2014` | `nederland_paspoort_nummer.Structure` |
| `SPECI201X` | `nederland_paspoort_nummer.Structure` |
| `SPECI201` | `nederland_paspoort_nummer.Length` |
| `§PECI2014` | `nederland_paspoort_nummer.Characters` |

## Format

9 characters: positions 1-2 [A-Z] except 'O', positions 3-8 [A-Z 0-9] except 'O', position 9 [0-9].

## Validation rules

Nine upper-case characters: two letters, six letters or digits, and a digit. The letter O is never used (the digit 0 is). No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§PECI2014` |
| `Length` | too few or too many characters once separators are removed | `SPECI201` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `SPOCI2014` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `NederlandPaspoortNummer` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `nederland-paspoort-nummer` for every input.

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

- [Dutch passport](https://en.wikipedia.org/wiki/Dutch_passport)
- [Specification](spec/index.md)
- Lily Design System `nederland-paspoort-nummer-input` and `nederland-paspoort-nummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
