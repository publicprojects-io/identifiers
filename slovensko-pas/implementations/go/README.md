# slovensko-pas-with-go

Validate the **National Passport Number** of **Slovakia** — Cestovný pas (Slovensko) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`slovensko-pas`](https://github.com/publicprojects-io/slovensko-pas/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine characters in the format XXNNNNNNN — two block letters followed by seven digits — with a ten-year validity.

**Where to find it:** Slovak passport (Cestovný pas); citizens who hold two passports simultaneously will only find the document number on the first one.

| | |
|---|---|
| Country | Slovakia (Slovensko), ISO 3166 code `SK` |
| Identifier | National Passport Number |
| Native name | Cestovný pas |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/slovensko-pas/implementations/go
```

The module needs Go 1.22 or later. Import it as `slovensko_pas "github.com/publicprojects-io/slovensko-pas/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
slovensko_pas.Validate("AB1234567") // nil
slovensko_pas.IsValid("AB1234567") // true

// A malformed value fails with the rule it broke.
errors.Is(slovensko_pas.Validate("§B1234567"), slovensko_pas.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	slovensko_pas "github.com/publicprojects-io/slovensko-pas/implementations/go"
)

func main() {
	typed := "AB1234567"
	if err := slovensko_pas.Validate(typed); err == nil {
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

	slovensko_pas "github.com/publicprojects-io/slovensko-pas/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, slovensko_pas.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, slovensko_pas.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, slovensko_pas.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, slovensko_pas.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, slovensko_pas.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(slovensko_pas.Validate("§B1234567")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	slovensko_pas "github.com/publicprojects-io/slovensko-pas/implementations/go"
)

func main() {
	id, err := slovensko_pas.Parse("AB1234567")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// AB1234567
	// stored 9 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	slovensko_pas "github.com/publicprojects-io/slovensko-pas/implementations/go"
)

func main() {
	fmt.Println(slovensko_pas.Compact("AB1234567"))
	// Output:
	// AB1234567
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	slovensko_pas "github.com/publicprojects-io/slovensko-pas/implementations/go"
)

func main() {
	inputs := []string{"AB1234567", "§B1234567", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if slovensko_pas.IsValid(value) {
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

	slovensko_pas "github.com/publicprojects-io/slovensko-pas/implementations/go"
)

func main() {
	_, err := slovensko_pas.Parse("§B1234567")
	var kind slovensko_pas.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == slovensko_pas.Characters)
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
| `AB1234567` | `nil` |
| `AB123456` | `slovensko_pas.Length` |
| `0B1234567` | `slovensko_pas.Structure` |
| `§B1234567` | `slovensko_pas.Characters` |

## Format

9 characters in the format XXNNNNNNN: 2 block letters and 7 digits; valid for 10 years.

## Validation rules

Two upper-case letters followed by seven digits. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§B1234567` |
| `Length` | too few or too many characters once separators are removed | `AB123456` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0B1234567` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `SlovenskoPas` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `slovensko-pas` for every input.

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

- [Slovak passport](https://en.wikipedia.org/wiki/Slovak_passport)
- [Specification](spec/index.md)
- Lily Design System `slovensko-pas-input` and `slovensko-pas-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
