# malaysia-kad-pengenalan-with-go

Validate the **MyKad Number (NRIC)** of **Malaysia** — Nombor Kad Pengenalan (MyKad) (Malaysia) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`malaysia-kad-pengenalan`](https://github.com/publicprojects-io/malaysia-kad-pengenalan/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit code for the place of birth (a state or a country), and a four-digit serial whose last digit is odd for a male and even for a female. There is no check digit.

**Where to find it:** Printed on the MyKad identity card, and asked for by hospitals, banks, schools, employers and government services.

| | |
|---|---|
| Country | Malaysia, ISO 3166 code `MY` |
| Identifier | MyKad Number (NRIC) |
| Native name | Nombor Kad Pengenalan (MyKad) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/malaysia-kad-pengenalan/implementations/go
```

The module needs Go 1.22 or later. Import it as `malaysia_kad_pengenalan "github.com/publicprojects-io/malaysia-kad-pengenalan/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
malaysia_kad_pengenalan.Validate("800101-14-5678") // nil
malaysia_kad_pengenalan.IsValid("800101-14-5678") // true

// A malformed value fails with the rule it broke.
errors.Is(malaysia_kad_pengenalan.Validate("§00101-14-5678"), malaysia_kad_pengenalan.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	malaysia_kad_pengenalan "github.com/publicprojects-io/malaysia-kad-pengenalan/implementations/go"
)

func main() {
	typed := "800101-14-5678"
	if err := malaysia_kad_pengenalan.Validate(typed); err == nil {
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

	malaysia_kad_pengenalan "github.com/publicprojects-io/malaysia-kad-pengenalan/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, malaysia_kad_pengenalan.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, malaysia_kad_pengenalan.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, malaysia_kad_pengenalan.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, malaysia_kad_pengenalan.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, malaysia_kad_pengenalan.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(malaysia_kad_pengenalan.Validate("§00101-14-5678")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	malaysia_kad_pengenalan "github.com/publicprojects-io/malaysia-kad-pengenalan/implementations/go"
)

func main() {
	id, err := malaysia_kad_pengenalan.Parse("800101-14-5678")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 800101145678
	// stored 12 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	malaysia_kad_pengenalan "github.com/publicprojects-io/malaysia-kad-pengenalan/implementations/go"
)

func main() {
	fmt.Println(malaysia_kad_pengenalan.Compact("800101-14-5678"))
	// Output:
	// 800101145678
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	malaysia_kad_pengenalan "github.com/publicprojects-io/malaysia-kad-pengenalan/implementations/go"
)

func main() {
	inputs := []string{"800101-14-5678", "§00101-14-5678", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if malaysia_kad_pengenalan.IsValid(value) {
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

	malaysia_kad_pengenalan "github.com/publicprojects-io/malaysia-kad-pengenalan/implementations/go"
)

func main() {
	_, err := malaysia_kad_pengenalan.Parse("§00101-14-5678")
	var kind malaysia_kad_pengenalan.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == malaysia_kad_pengenalan.Characters)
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
| `800101-14-5678` | `nil` |
| `801301-14-5678` | `malaysia_kad_pengenalan.Date` |
| `800431-14-5678` | `malaysia_kad_pengenalan.Date` |
| `800101-14-567` | `malaysia_kad_pengenalan.Length` |
| `800101-14-567x` | `malaysia_kad_pengenalan.Characters` |
| `990229-14-5678` | `nil` |
| `800230-14-5678` | `malaysia_kad_pengenalan.Date` |
| `§00101-14-5678` | `malaysia_kad_pengenalan.Characters` |

## Format

Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit code for the place of birth (a state or a country), and a four-digit serial whose last digit is odd for a male and even for a female. There is no check digit.

## Validation rules

Twelve digits: YYMMDD, a two-digit place code and four more. There is no check digit, so the date (its century is not encoded) is the only rule.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `800101-14-567x` |
| `Length` | too few or too many characters once separators are removed | `800101-14-567` |
| `Date` | the embedded date of birth is not a real calendar date | `801301-14-5678` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `MalaysiaKadPengenalan` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `malaysia-kad-pengenalan` for every input.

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

- [MyKad](https://en.wikipedia.org/wiki/MyKad)
- [Specification](spec/index.md)
- Lily Design System `malaysia-kad-pengenalan-input` and `malaysia-kad-pengenalan-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
