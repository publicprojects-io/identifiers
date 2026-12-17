# osterreich-sozialversicherungsnummer-with-go

Validate the **Social Insurance Number (SVNR)** of **Austria** — Sozialversicherungsnummer (SVNR) (Österreich) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`osterreich-sozialversicherungsnummer`](https://github.com/publicprojects-io/osterreich-sozialversicherungsnummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by one and the check digit recalculated.

**Where to find it:** Printed on the e-card (the Austrian health-insurance chip card) and required for every statutory health-insurance (Sozialversicherung), pension, and employment record.

| | |
|---|---|
| Country | Austria (Österreich), ISO 3166 code `AT` |
| Identifier | Social Insurance Number (SVNR) |
| Native name | Sozialversicherungsnummer (SVNR) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/osterreich-sozialversicherungsnummer/implementations/go
```

The module needs Go 1.22 or later. Import it as `osterreich_sozialversicherungsnummer "github.com/publicprojects-io/osterreich-sozialversicherungsnummer/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
osterreich_sozialversicherungsnummer.Validate("1237 010180") // nil
osterreich_sozialversicherungsnummer.IsValid("1237 010180") // true

// A malformed value fails with the rule it broke.
errors.Is(osterreich_sozialversicherungsnummer.Validate("§237 010180"), osterreich_sozialversicherungsnummer.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	osterreich_sozialversicherungsnummer "github.com/publicprojects-io/osterreich-sozialversicherungsnummer/implementations/go"
)

func main() {
	typed := "1237 010180"
	if err := osterreich_sozialversicherungsnummer.Validate(typed); err == nil {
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

	osterreich_sozialversicherungsnummer "github.com/publicprojects-io/osterreich-sozialversicherungsnummer/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, osterreich_sozialversicherungsnummer.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, osterreich_sozialversicherungsnummer.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, osterreich_sozialversicherungsnummer.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, osterreich_sozialversicherungsnummer.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, osterreich_sozialversicherungsnummer.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(osterreich_sozialversicherungsnummer.Validate("§237 010180")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	osterreich_sozialversicherungsnummer "github.com/publicprojects-io/osterreich-sozialversicherungsnummer/implementations/go"
)

func main() {
	id, err := osterreich_sozialversicherungsnummer.Parse("1237 010180")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 1237010180
	// stored 10 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	osterreich_sozialversicherungsnummer "github.com/publicprojects-io/osterreich-sozialversicherungsnummer/implementations/go"
)

func main() {
	fmt.Println(osterreich_sozialversicherungsnummer.Compact("1237 010180"))
	// Output:
	// 1237010180
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	osterreich_sozialversicherungsnummer "github.com/publicprojects-io/osterreich-sozialversicherungsnummer/implementations/go"
)

func main() {
	inputs := []string{"1237 010180", "§237 010180", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if osterreich_sozialversicherungsnummer.IsValid(value) {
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

	osterreich_sozialversicherungsnummer "github.com/publicprojects-io/osterreich-sozialversicherungsnummer/implementations/go"
)

func main() {
	_, err := osterreich_sozialversicherungsnummer.Parse("§237 010180")
	var kind osterreich_sozialversicherungsnummer.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == osterreich_sozialversicherungsnummer.Characters)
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
| `1237 010180` | `nil` |
| `1238 010180` | `osterreich_sozialversicherungsnummer.Checksum` |
| `1237 320180` | `osterreich_sozialversicherungsnummer.Date` |
| `1237 01018` | `osterreich_sozialversicherungsnummer.Length` |
| `0237010180` | `osterreich_sozialversicherungsnummer.Structure` |
| `§237 010180` | `osterreich_sozialversicherungsnummer.Characters` |

## Format

Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by one and the check digit recalculated.

## Validation rules

Ten digits: a three-digit serial (the first not zero), a check digit, and the date of birth DDMMYY. The check is the sum of the other nine digits times 3 7 9 5 8 4 2 1 6 modulo 11; a remainder of 10 is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§237 010180` |
| `Length` | too few or too many characters once separators are removed | `1237 01018` |
| `Structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0237010180` |
| `Date` | the embedded date of birth is not a real calendar date | `1237 320180` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1238 010180` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `OsterreichSozialversicherungsnummer` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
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
- **Same as Rust.** Results match the Rust crate `osterreich-sozialversicherungsnummer` for every input.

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

- [Sozialversicherungsnummer](https://de.wikipedia.org/wiki/Sozialversicherungsnummer)
- [Specification](spec/index.md)
- Lily Design System `osterreich-sozialversicherungsnummer-input` and `osterreich-sozialversicherungsnummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
