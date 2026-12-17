# sakartvelo-piradi-nomeri-with-go

Validate the **Personal Number** of **Georgia** — პირადი ნომერი (Piradi nomeri) (საქართველო (Sakartvelo)) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`sakartvelo-piradi-nomeri`](https://github.com/publicprojects-io/sakartvelo-piradi-nomeri/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and digits can be checked. The same number is a citizen's tax identification number.

**Where to find it:** Printed on the Georgian identity card, passport and birth certificate, and used as the tax number by the Revenue Service.

| | |
|---|---|
| Country | Georgia (საქართველო (Sakartvelo)), ISO 3166 code `GE` |
| Identifier | Personal Number |
| Native name | პირადი ნომერი (Piradi nomeri) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/sakartvelo-piradi-nomeri/implementations/go
```

The module needs Go 1.22 or later. Import it as `sakartvelo_piradi_nomeri "github.com/publicprojects-io/sakartvelo-piradi-nomeri/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
sakartvelo_piradi_nomeri.Validate("01001012345") // nil
sakartvelo_piradi_nomeri.IsValid("01001012345") // true

// A malformed value fails with the rule it broke.
errors.Is(sakartvelo_piradi_nomeri.Validate("§1001012345"), sakartvelo_piradi_nomeri.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	sakartvelo_piradi_nomeri "github.com/publicprojects-io/sakartvelo-piradi-nomeri/implementations/go"
)

func main() {
	typed := "01001012345"
	if err := sakartvelo_piradi_nomeri.Validate(typed); err == nil {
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

	sakartvelo_piradi_nomeri "github.com/publicprojects-io/sakartvelo-piradi-nomeri/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, sakartvelo_piradi_nomeri.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, sakartvelo_piradi_nomeri.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, sakartvelo_piradi_nomeri.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, sakartvelo_piradi_nomeri.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, sakartvelo_piradi_nomeri.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(sakartvelo_piradi_nomeri.Validate("§1001012345")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	sakartvelo_piradi_nomeri "github.com/publicprojects-io/sakartvelo-piradi-nomeri/implementations/go"
)

func main() {
	id, err := sakartvelo_piradi_nomeri.Parse("01001012345")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 01001012345
	// stored 11 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	sakartvelo_piradi_nomeri "github.com/publicprojects-io/sakartvelo-piradi-nomeri/implementations/go"
)

func main() {
	fmt.Println(sakartvelo_piradi_nomeri.Compact("01001012345"))
	// Output:
	// 01001012345
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	sakartvelo_piradi_nomeri "github.com/publicprojects-io/sakartvelo-piradi-nomeri/implementations/go"
)

func main() {
	inputs := []string{"01001012345", "§1001012345", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if sakartvelo_piradi_nomeri.IsValid(value) {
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

	sakartvelo_piradi_nomeri "github.com/publicprojects-io/sakartvelo-piradi-nomeri/implementations/go"
)

func main() {
	_, err := sakartvelo_piradi_nomeri.Parse("§1001012345")
	var kind sakartvelo_piradi_nomeri.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == sakartvelo_piradi_nomeri.Characters)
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
| `01001012345` | `nil` |
| `0100101234` | `sakartvelo_piradi_nomeri.Length` |
| `§1001012345` | `sakartvelo_piradi_nomeri.Characters` |

## Format

Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and digits can be checked. The same number is a citizen's tax identification number.

## Validation rules

Eleven digits, the personal number: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and the digits are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1001012345` |
| `Length` | too few or too many characters once separators are removed | `0100101234` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `SakartveloPiradiNomeri` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `sakartvelo-piradi-nomeri` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `sakartvelo-piradi-nomeri-input` and `sakartvelo-piradi-nomeri-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
